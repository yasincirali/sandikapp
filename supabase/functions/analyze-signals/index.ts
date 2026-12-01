// Analyze Signals Edge Function — SUNUCU TARAFLI ANALİZ
//
// pg_cron tarafından tetiklenir. Her kullanıcının portföyünü sunucuda analiz
// eder ve eşiği geçen sinyaller için GERÇEK push notification gönderir.
//
// ── Neden değişti ───────────────────────────────────────────────────────────
// Önceki sürüm "hibrit" idi: cron yalnızca data-only bir tetik atıyor, analizi
// client yapıyordu. Bu tasarımın kırılma noktası: bildirim `flutter_local_
// notifications` ile üretiliyordu, yani Dart kodunun ÇALIŞIYOR olması
// gerekiyordu. Uygulama kapalıyken arka plan handler'ı yalnızca Firebase'i
// başlatıp çıkıyordu → kullanıcı hiçbir zaman bildirim almıyordu. iOS'ta
// `content-available` sessiz mesajları zaten garanti edilmez.
//
// Artık analiz burada yapılır ve FCM `notification` payload'ı gönderilir —
// uygulama kapalı olsa da sistem bildirimi gösterir.
//
// ── Maliyet ─────────────────────────────────────────────────────────────────
// Fiyat çekimi sembol başına TEK sefer yapılır ve `price_history_cache`
// üzerinden tüm kullanıcılar arasında paylaşılır (bkz. _shared/price_history.ts).
// Böylece istek sayısı kullanıcı sayısıyla değil portföy çeşitliliğiyle
// ölçeklenir; Supabase ve FCM ücretsiz katmanlarında kalınır.

import { createClient, SupabaseClient } from 'jsr:@supabase/supabase-js@2';

import {
  analyze,
  AssetType,
  DEFAULT_INDICATORS,
  SignalType,
  summarize,
} from '../_shared/technical_analysis.ts';
import {
  loadPriceHistories,
  SINYAL_CACHE_TTL_MS,
  MIN_POINTS,
  resolveSymbol,
} from '../_shared/price_history.ts';
import { acikPozisyonLotlari } from '../_shared/positions.ts';
import { cronSecretZorunlu, cronYetkisiVarMi } from '../_shared/cron_auth.ts';
import { borsaKapaliGunMu } from '../_shared/piyasa_takvimi.ts';
import {
  createAccessToken,
  sendFcmNotification,
  ServiceAccount,
  shortLabel,
} from '../_shared/fcm.ts';
import { dedupeTokensByDevice, ekHesap, ekHesapSatirlari, TokenRow } from '../_shared/push_tokens.ts';

// Testler (`device_token_dedup_test`) bu modülden okuyor; kaynağı `_shared`.
export { buildMessage, dedupeTokensByDevice, shortLabel };

const corsHeaders = {
  // Tarayıcı çağrısı yok — cron/pg_net sunucudan sunucuya (2026-09 L4);
  // Allow-Origin '*' bilinçli olarak yok.
  'Access-Control-Allow-Headers':
    'authorization, x-client-info, apikey, content-type, x-cron-secret',
};


function jsonResponse(body: unknown, status = 200) {
  return new Response(JSON.stringify(body), {
    status,
    headers: { ...corsHeaders, 'Content-Type': 'application/json' },
  });
}

// ── Bildirim metni ──────────────────────────────────────────────────────────
//
// Yasal not: "AL/SAT sinyali" yerine trend yönü ifadesi kullanılır ve
// "Yatırım tavsiyesi değildir" ibaresi eklenir — client'taki
// `NotificationService.sendSignalNotification` ile aynı dil.

function buildMessage(
  assetName: string,
  signal: SignalType,
  buyCount: number,
  sellCount: number,
  ticker = '',
  secenek: { toplam?: number; donus?: boolean; adlar?: string[] } = {},
): { title: string; body: string } {
  // Güvenin paydası OYLAMAYA GİREN TÜM göstergeler (eşik kontrolüyle aynı
  // tanım). 2026-10-11'e kadar yukarı+aşağı kullanılıyordu: 2 yukarı 1 nötr
  // durumda push "güven %100", uygulama "%67" diyordu (denetim bulgu 7).
  // [toplam] verilmeyen eski çağıranlar için eski tanım korunur.
  const total = secenek.toplam ?? buyCount + sellCount;
  const disclaimer = 'Yatırım tavsiyesi değildir.';
  const etiket = shortLabel(assetName, ticker);

  // Yön OKU başlıkta, en solda.
  //
  // Kilit ekranında bildirimler yığın halinde görünür ve kullanıcı önce
  // sol kenarı tarar. Ok, metni okumadan önce yönü verir — emoji yerine
  // ▲▼ tercih edildi: finansal ciddiyeti korur, her yazı tipinde aynı
  // görünür ve VoiceOver bunu "yukarı üçgen" diye okur (emoji'nin uzun
  // sesli adı yerine).
  //
  // Yön RENKLE anlatılmaz — bildirim yüzeyinde renk kontrolü yoktur.
  // Bu, uygulamadaki "kazanç/kayıp yalnızca renkle anlatılamaz" kuralının
  // aynısıdır.

  if (signal === 'neutral') {
    return {
      title: `◆ ${etiket} · yön belirsiz`,
      body: `Göstergeler bölünmüş: ${buyCount} yukarı, ${sellCount} aşağı. ` +
        disclaimer,
    };
  }

  const isBuy = signal === 'buy';
  const lehte = isBuy ? buyCount : sellCount;
  // Sayım gövdede AÇIKÇA verilir ("5/8 gösterge yukarı"): "çoğunluğu yukarı"
  // 4/6 ile 6/6 farkını gizliyordu. Eskiden yanına "güven %X" yazılıyordu;
  // bu bir oy oranı ama olasılık/başarı iddiası gibi okunuyordu (SPK dili,
  // 2026-11-30), o yüzden yüzde yok, yalnız sayım var.

  // Oyların çoğu ortalamaya dönüş göstergelerinden geliyorsa (RSI,
  // Bollinger…) "al" aşırı satım demektir: fiyat düşmüştür. Bunu "yukarı
  // yönlü" diye yazmak sert düşüşte "▲ yukarı" bildirimi gönderiyordu
  // (denetim 2026-10-11, bulgu 1). Ok, fiyatın son hareketini gösterir.
  // Hangi göstergeler (2026-12-01): "5/8 gösterge yukarı" kişiye neyin
  // değiştiğini söylemiyordu; kendi kurduğu RSI'ı mı, trendi mi, uygulamayı
  // açmadan bilemiyordu. Adlar parametresiz ("RSI (14)" → "RSI"), en fazla
  // dört + kalan sayısı: kilit ekranında gövde kısa kalır. Verilmezse metin
  // birebir eski.
  const adlar = adListesi(secenek.adlar);

  if (secenek.donus) {
    const bolge = isBuy ? 'aşırı satım' : 'aşırı alım';
    return {
      title: isBuy ? `▼ ${etiket} · aşırı satım bölgesinde` : `▲ ${etiket} · aşırı alım bölgesinde`,
      body: `${lehte}/${total} gösterge ${bolge} gösteriyor${adlar}. ${disclaimer}`,
    };
  }

  return {
    title: isBuy ? `▲ ${etiket} · yukarı yönlü` : `▼ ${etiket} · aşağı yönlü`,
    body: `${lehte}/${total} gösterge ${isBuy ? 'yukarı' : 'aşağı'}${adlar}. ${disclaimer}`,
  };
}

/// " (RSI, MACD, Bollinger)" ya da boş. İstemci eşi
/// `NotificationService.sinyalAdListesi`.
export function adListesi(adlar: string[] | undefined): string {
  if (!adlar || adlar.length === 0) return '';
  const kisa = adlar.map((a) => a.replace(/\s*\(.*\)\s*$/, '').trim()).filter((a) => a.length > 0);
  if (kisa.length === 0) return '';
  const ilk = kisa.slice(0, 4).join(', ');
  return kisa.length > 4 ? ` (${ilk} +${kisa.length - 4})` : ` (${ilk})`;
}

// ── Veri tipleri ────────────────────────────────────────────────────────────

interface AssetRow {
  id: string;
  user_id: string;
  name: string;
  ticker: string;
  type: string;
  is_manual_price: boolean | null;
  kind: string | null;
  // Netleme alanları (bkz. `_shared/positions.ts`). Bunlar çekilmezse
  // tamamen satılmış pozisyonlar açık sanılır ve bildirim gitmeye devam
  // eder — kullanıcının "varlığım değil ama push'u geliyor" şikâyeti.
  quantity: number | null;
  sub_category: string | null;
  currency: string | null;
  // Mezar taşı (`delete_log`) okuması için — silinen pozisyon susturulur.
  added_date: string | null;
  ref_asset_id: string | null;
}

interface PrefRow {
  user_id: string;
  asset_type: string;
  threshold: number;
  indicators: string[];
  neutral_push: boolean;
  signals_enabled: boolean;
  frequency?: SignalFrequency;
  notify_hours?: number[];
  window_start?: number;
  window_end?: number;
  last_notified_at?: string | null;
  /// 0142: gösterge id → {periyot…}. Yalnız Premium/admin istemci yazar.
  parametreler?: Record<string, unknown> | null;
}

type SignalFrequency =
  | 'hourly'
  | 'every_2h'
  | 'every_3h'
  | 'twice_daily'
  | 'daily';

const DEFAULT_THRESHOLD = 70;

/// Bildirim penceresi — TR saati. Kullanıcı bunun dışına çıkamaz.
const DEFAULT_WINDOW_START = 10;
const DEFAULT_WINDOW_END = 18;
const DEFAULT_FREQUENCY: SignalFrequency = 'twice_daily';
const DEFAULT_NOTIFY_HOURS = [11, 15];

/// Periyodik sıklıklar için saat cinsinden aralık.
const PERIOD_HOURS: Partial<Record<SignalFrequency, number>> = {
  hourly: 1,
  every_2h: 2,
  every_3h: 3,
};

// NOT (2026-10-10, Premium netleştirmesi): "tek varlıkta bildirim"
// (`ucretsizVarlikFiltresi`, secret `SINYAL_UCRETSIZ_VARLIK`, tablo
// `sinyal_varlik_secimi` 0126) kapısı söküldü; secret canlıda hiç
// konmamıştı. Tablo eski build'ler yazabildiği için yerinde; burada okunmaz.

/// 10:00–18:00 penceresinde günde en fazla kaç tur. İstemcideki
/// `SignalFrequency.gunlukEnFazla` ile birebir (`sinyal_slot_kapisi_test`).
export const GUNLUK_EN_FAZLA: Record<SignalFrequency, number> = {
  hourly: 9,
  every_2h: 5,
  every_3h: 3,
  twice_daily: 2,
  daily: 1,
};

/// Ücretsiz sürümün günlük bildirim kapısı (Premium planı, 2026-10-08;
/// 2026-10-10 akşam yeniden: yasin "olur ama limitli sayıda yapabilmeli").
///
/// Tercih satırı DEĞİŞTİRİLMEZ: kullanıcının seçtiği sıklık saklı kalır,
/// Premium alınca kendiliğinden geri gelir. Yalnız bu turun kararı için
/// sığdırılmış bir kopya döner: sığmayan sıklık "günde 1 kez"e, saati
/// seçtiği İLK saate (yoksa 11:00, yani sabah) iner. `slot` 0 ya da
/// tanımsızsa kapı kapalıdır ve tercih olduğu gibi döner.
export function slotaSigdir<
  T extends { frequency?: SignalFrequency; notify_hours?: number[] },
>(pref: T | undefined, slot: number | undefined): T | undefined {
  if (!slot || slot <= 0) return pref;
  const freq = pref?.frequency ?? DEFAULT_FREQUENCY;
  if (GUNLUK_EN_FAZLA[freq] <= slot) return pref;
  // Periyodik sıklıkta `notify_hours` eski bir seçimden kalmış olabilir;
  // orada anlamlı tek saat varsayılanın ilkidir.
  const saatli = freq === 'daily' || freq === 'twice_daily';
  const ilk = (saatli ? pref?.notify_hours?.[0] : undefined)
    ?? DEFAULT_NOTIFY_HOURS[0];
  return { ...(pref ?? {}), frequency: 'daily', notify_hours: [ilk] } as T;
}

/// Ücretsiz bildirimin göstergeleri (yasin, 2026-10-10 akşam): en yaygın
/// üçü. İstemcideki `IndicatorId.ucretsiz` ile birebir
/// (`sinyal_ucretsiz_bildirim_test`).
export const UCRETSIZ_GOSTERGELER: readonly string[] = ['rsi', 'macd', 'bollinger'];

/// Bir kullanıcının bu turdaki bildirim kuralı, sunucu kapısı açıkken
/// (`premium_ayar.kapi_acik`, paywall'la birlikte açılır).
///
///  - Premium (geçerli hak ya da admin): seçtiği göstergeler (ileri üçü
///    dahil), periyotları, sıklığı.
///  - Ücretsiz: seçtiği göstergelerin yalnız ücretsiz üçü, varsayılan
///    periyotlar, günde [slot] tur. Seçtiği göstergelerin hiçbiri ücretsiz
///    değilse bildirim yok (null).
///
/// Kapı kapalıyken çağrılmaz: davranış birebir eskisi. İstemci eşi
/// `sinyalBildirimiSiniriProvider`.
export function bildirimKurali(
  gostergeler: readonly string[],
  premium: boolean,
  slot: number,
): { gostergeler: string[]; ileri: boolean; parametre: boolean; slot: number } | null {
  if (premium) return { gostergeler: [...gostergeler], ileri: true, parametre: true, slot: 0 };
  const ucretsiz = gostergeler.filter((g) => UCRETSIZ_GOSTERGELER.includes(g));
  if (ucretsiz.length === 0) return null;
  return { gostergeler: ucretsiz, ileri: false, parametre: false, slot };
}

/// Şu anki TR saati (0-23). Sunucu UTC çalışır; TR sabit UTC+3
/// (2016'dan beri yaz saati uygulaması yok, bu yüzden ofset sabit).
function istanbulHour(now: Date): number {
  return (now.getUTCHours() + 3) % 24;
}

/// Bu tercih için ŞU AN bildirim gönderilmeli mi?
///
/// İki kural birlikte çalışır:
///   1. Şu anki TR saati kullanıcının penceresinde olmalı (varsayılan 10–18).
///   2. Sıklığa göre sıra gelmiş olmalı:
///      - periyodik (hourly/2h/3h): son gönderimden beri yeterli süre geçti mi.
///        Süre bazlı olması önemli — cron bir turu kaçırırsa bir sonrakinde
///        telafi edilir, slot bazlı olsa o gönderim tamamen kaybolurdu.
///      - twice_daily/daily: şu anki saat, seçilen saatlerden biri mi.
/// Ardışık iki bildirim arasındaki asgari süre — ZIPLAMA bastırıcı.
///
/// Güven eşiğin hemen etrafında salınırsa sinyal AL → NÖTR → AL → NÖTR
/// gidip gelir ve saf "değişti mi" kuralı her geçişte bildirim üretir:
/// kullanıcı yarım saatte dört bildirim alır, içerik neredeyse aynıdır.
const DEDUP_COOLDOWN_SAAT = 2;

/// Sinyal DEĞİŞMESE bile hatırlatma aralığı.
///
/// Saf de-dup kalıcı sessizlik üretiyordu: sinyal SAT'ta takılı kalırsa
/// süresiz hiçbir bildirim gitmez. 2026-08-09 → 08-18 arası tam bu yaşandı
/// (dokuz gün sessizlik) ve sistem "bozuk" göründü. Durum sürüyorsa günde
/// bir kez hatırlatmak hem bilgilendirir hem spam yapmaz.
const DEDUP_TEKRAR_SAAT = 24;

/// Aynı sinyalde "yeni bilgi" sayılan asgari güven artışı (puan).
///
/// SAT %50 ile SAT %85 aynı şey değildir; ikincisi göstergelerin çok daha
/// güçlü uzlaştığını söyler. Saf de-dup bunu sessizce yutuyordu.
/// Yalnızca ARTIŞ tetikler — güvenin düşmesi zaten daha zayıf bir sinyaldir
/// ve kullanıcıyı uyandırmayı hak etmez.
const DEDUP_GUVEN_SICRAMASI = 15;

/// Bu sinyal için bildirim gönderilmeli mi? (de-dup kuralı)
///
/// Üç mekanizma birlikte çalışır — alarm sistemlerinin (Alertmanager,
/// PagerDuty) yerleşik kalıbı:
///
///   1. **Deduplication** — aynı sinyal art arda bildirilmez.
///   2. **Cooldown** — sinyal değişse bile çok sık bildirilmez (zıplama).
///   3. **Repeat interval** — sinyal değişmese bile durum sürüyorsa
///      günde bir hatırlatılır.
///
/// Ek olarak: aynı sinyalde güven anlamlı biçimde SIÇRADIYSA bu yeni
/// bilgidir ve cooldown dışında bildirilir.
///
/// [oncekiSinyal] son PUSH EDİLEN sinyal (`signal_state`). Kullanıcının
/// sildiği bildirim geçmişinden BAĞIMSIZDIR — geçmişe bakılsaydı liste
/// temizlenince aynı sinyal yeniden gönderilirdi.
///
/// [oncekiGuven] / [sonBildirim] `null` ise "bilinmiyor" demektir (eski
/// satırlar, migration 0038 öncesi). O durumda güvenli tarafa düşülür ve
/// gönderilir: sessiz kalmaktansa bir kez fazla bildirmek yeğdir.
export function shouldSendSignal(
  oncekiSinyal: string | undefined,
  yeniSinyal: string,
  opts?: {
    oncekiGuven?: number | null;
    yeniGuven?: number;
    sonBildirim?: Date | null;
    simdi?: Date;
  },
): boolean {
  // Hiç gönderilmemişse ilk bildirim gider.
  if (oncekiSinyal === undefined) return true;

  const simdi = opts?.simdi ?? new Date();
  const sonBildirim = opts?.sonBildirim ?? null;

  // Zaman bilgisi yoksa eski davranışa düş (yalnızca "değişti mi").
  const gecenSaat = sonBildirim === null
    ? null
    : (simdi.getTime() - sonBildirim.getTime()) / 3_600_000;

  const degisti = oncekiSinyal !== yeniSinyal;

  if (degisti) {
    // Değişim VAR ama çok yakın zamanda bildirim yapıldıysa bastır —
    // zıplamanın tek çaresi budur. Bilinmiyorsa gönder.
    if (gecenSaat === null) return true;
    return gecenSaat >= DEDUP_COOLDOWN_SAAT;
  }

  // Buradan sonrası: sinyal AYNI.
  //
  // Damga yoksa GÖNDER. Burası bir kez `false` döndürülerek kuruldu ve
  // üretimde kilitlenme yarattı: `notified_at` yalnızca başarılı gönderimde
  // yazılır, dolayısıyla "damga yok → gönderme" demek "damga hiç oluşmaz →
  // bir daha asla gönderme" demekti. 24 saatlik hatırlatma da dahil hiçbir
  // kural devreye giremiyordu.
  //
  // Bir kez fazla bildirmek süresiz sessizlikten iyidir; üstelik o tek
  // gönderim damgayı yazar ve satır normal rejime döner.
  if (gecenSaat === null) return true;

  // Durum sürüyor — günlük hatırlatma zamanı geldiyse bildir.
  if (gecenSaat >= DEDUP_TEKRAR_SAAT) return true;

  // Aynı sinyal ama güven anlamlı biçimde arttıysa bu yeni bilgidir.
  const oncekiGuven = opts?.oncekiGuven;
  const yeniGuven = opts?.yeniGuven;
  if (
    oncekiGuven != null && yeniGuven != null &&
    yeniGuven - oncekiGuven >= DEDUP_GUVEN_SICRAMASI
  ) {
    // Sıçrama da cooldown'a tabidir; aksi halde eşik civarında salınan
    // güven yeni bir spam kaynağı olur.
    return gecenSaat >= DEDUP_COOLDOWN_SAAT;
  }

  return false;
}


/// De-dup anahtarı: LOT değil POZİSYON.
///
/// `signal_state` eskiden lot id'siyle anahtarlıydı; `collapseLotsToPositions`
/// döngüyü pozisyona indirgese de hafıza temsilci lot'un id'sinde kalıyordu.
/// Temsilci silinince (yumuşak silme) pozisyon yeni bir temsilciye geçer ve
/// de-dup hafızası sıfırlanırdı — kullanıcı o varlık için bir kez fazladan
/// bildirim alırdı (TECHNICAL_DEBT "signal_state hâlâ lot başına anahtarlı").
///
/// Anahtar `pos:<tür>|<TICKER>`; tür + ticker, lot'tan bağımsız pozisyon
/// kimliğidir (istemcideki `positionKey` ile aynı fikir). Ticker'sız lot
/// zaten sinyal üretemez (`resolveSymbol` boş döner); yine de anahtar
/// tanımlı kalsın diye lot id'sine düşer. Migration 0062 eski satırları bu
/// biçime taşır; `signal_state.asset_id` sütunu adını korur, içeriği artık bu.
export function positionKeyOf(
  a: { id: string; type: string; ticker?: string | null },
): string {
  const t = (a.ticker ?? '').trim().toUpperCase();
  return t ? `pos:${a.type}|${t}` : a.id;
}

/// De-dup hafızasının bellek içi anahtarı: `<user_id>|<pozisyon anahtarı>`.
///
/// Pozisyon anahtarı (0062'den beri `signal_state.asset_id` sütununda duran
/// değer) kullanıcılar arasında ORTAKTIR — `pos:hisse|THYAO.IS` aynı hisseyi
/// tutan herkeste aynıdır. Tablonun PK'sı `(user_id, asset_id)` olduğu için
/// veritabanı tarafı doğru; hata yalnızca fonksiyonun tüm kullanıcıların
/// satırlarını TEK haritaya doldurduğu yerdeydi: A'nın durumu B'ninkini
/// eziyor, B'nin push'u susuyor ve B'nin durumu hiç yazılmıyordu.
export function signalStateKey(userId: string, posKey: string): string {
  return `${userId}|${posKey}`;
}

export function collapseLotsToPositions<T extends { id: string; user_id: string; type: string }>(
  assets: T[],
  symbolOf: (a: T) => string | undefined,
): T[] {
  const temsilci = new Map<string, T>();
  for (const a of assets) {
    const sym = symbolOf(a);
    // Sembolü çözülemeyen lot gruplanamaz; döngü zaten onu eleyecek.
    if (!sym) continue;
    const key = `${a.user_id}|${a.type}|${sym}`;
    const mevcut = temsilci.get(key);
    if (mevcut === undefined || a.id < mevcut.id) {
      temsilci.set(key, a);
    }
  }
  return [...temsilci.values()];
}

export function shouldNotifyNow(
  pref: {
    frequency?: SignalFrequency;
    notify_hours?: number[];
    window_start?: number;
    window_end?: number;
    last_notified_at?: string | null;
  } | undefined,
  now: Date,
): boolean {
  const freq = pref?.frequency ?? DEFAULT_FREQUENCY;
  const wStart = pref?.window_start ?? DEFAULT_WINDOW_START;
  const wEnd = pref?.window_end ?? DEFAULT_WINDOW_END;
  const hour = istanbulHour(now);

  // Pencere dışında hiçbir koşulda bildirim yok.
  if (hour < wStart || hour > wEnd) return false;

  const periodHours = PERIOD_HOURS[freq];
  if (periodHours !== undefined) {
    const last = pref?.last_notified_at
      ? new Date(pref.last_notified_at)
      : null;
    if (last === null) return true; // hiç gönderilmemiş → ilk tur
    const gecenSaat = (now.getTime() - last.getTime()) / 3_600_000;
    // 5 dakikalık tolerans (0.0833 saat): cron tam saat başında tetiklenmeyip
    // birkaç saniye/dakika kayabilir; tolerans olmazsa "saatlik" bildirim her
    // turda bir sonraki saate ötelenirdi.
    //
    // Tolerans DAR tutulmalı: yarım saat gibi geniş bir pay, saatlik periyodu
    // fiilen yarım saatliğe çevirir (30 dk önce gönderilmişken yeniden
    // gönderilir). Bu tam olarak testin yakaladığı hataydı.
    const TOLERANS_SAAT = 5 / 60;
    return gecenSaat >= periodHours - TOLERANS_SAAT;
  }

  // twice_daily / daily → seçilen saatlerden biri mi?
  const hours = pref?.notify_hours?.length
    ? pref.notify_hours
    : DEFAULT_NOTIFY_HOURS;
  if (!hours.includes(hour)) return false;

  // Aynı saat içinde ikinci kez çalışırsa tekrar gönderme.
  const last = pref?.last_notified_at ? new Date(pref.last_notified_at) : null;
  if (last === null) return true;
  const gecenSaat = (now.getTime() - last.getTime()) / 3_600_000;
  return gecenSaat >= 1;
}

/// Sinyal üretilebilen türler ('diger' elle fiyatlanır, seri yoktur;
/// 'mevduat'ın piyasa serisi yoktur, değeri sözleşmeden gelir — 0088).
/// 'bes' TEFAS emeklilik fonudur ve fon gibi analiz edilir (`analizTuru`).
///
/// Kripto 2026-09-28'de eklendi (kullanıcı isteği: "kripto ve eklenecek tüm
/// yeni kategoriler için sinyal ayarları olmalı"). Seri Binance günlük
/// mumlarından, TL'ye çevrilmiş (`price_history.ts` → `fetchKripto`).
/// İstemcideki `sinyal_turleri_test` bu kümeyi `AssetType` ile karşılaştırır:
/// yeni tür eklenince burası da güncellenmezse test kırılır.
///
/// Eurobond 2026-10-08'de eklendi (aynı kural). Seri Börse Frankfurt günlük
/// TEMİZ fiyatı (`price_history.ts` → `fetchEurobond`), grafikle aynı kaynak.
/// Göstergeler varsayılan (hisse dışı) parametrelerle hesaplanır.
export const ANALYZABLE = new Set(['hisse', 'fon', 'bes', 'altin', 'doviz', 'emtia', 'kripto', 'eurobond']);

/// Göstergelerin hangi tür parametreleriyle hesaplanacağı: BES fonu fon
/// parametreleriyle (MACD 8/21, MA 10/30). İstemci eşi
/// `AssetType.fiyatlamaTuru`.
export function analizTuru(tur: string): AssetType {
  return (tur === 'bes' ? 'fon' : tur) as AssetType;
}

Deno.serve(async (request) => {
  if (request.method === 'OPTIONS') {
    return new Response('ok', { headers: corsHeaders });
  }

  try {
    const supabaseUrl = Deno.env.get('SUPABASE_URL');
    const serviceRoleKey = Deno.env.get('SUPABASE_SERVICE_ROLE_KEY');
    const fcmProjectId = Deno.env.get('FCM_PROJECT_ID');
    const fcmServiceAccountJson = Deno.env.get('FCM_SERVICE_ACCOUNT_JSON');
    const cronSecret = Deno.env.get('ANALYZE_SIGNALS_CRON_SECRET');

    // FAIL-CLOSED: secret yoksa 503 (bkz. cron_auth.ts). Sonra header kontrolü.
    const eksik = cronSecretZorunlu(cronSecret, 'ANALYZE_SIGNALS_CRON_SECRET');
    if (eksik) return eksik;
    const yetkisiz = cronYetkisiVarMi(request, cronSecret);
    if (yetkisiz) return yetkisiz;

    // Env denetimi kapıdan SONRA (2026-09-23 denetimi L2): önceden kapıdan
    // önce atılıyordu ve yetkisiz çağıran hata metnini/eksik secret adlarını
    // görebiliyordu.
    // SUPABASE_URL / SUPABASE_SERVICE_ROLE_KEY platform tarafından otomatik
    // enjekte edilir (elle girilemez — `SUPABASE_` öneki rezerve). Yoksa
    // runtime bozuk demektir, secret eksikliği değil.
    if (!supabaseUrl || !serviceRoleKey) {
      throw new Error(
        'SUPABASE_URL / SUPABASE_SERVICE_ROLE_KEY runtime tarafından '
        + 'sağlanmadı. Bunlar otomatik enjekte edilir; elle secret olarak '
        + 'eklenemez.',
      );
    }
    if (!fcmProjectId || !fcmServiceAccountJson) {
      throw new Error(
        'FCM secret\'ları eksik. Gerekli: FCM_PROJECT_ID, '
        + 'FCM_SERVICE_ACCOUNT_JSON. Bkz. README → "Secret\'lar".',
      );
    }

    let slot = 'unknown';
    let dryRun = false;
    try {
      const body = await request.json();
      if (typeof body?.slot === 'string') slot = body.slot;
      // dry_run: push göndermeden analizi çalıştırır (deploy sonrası doğrulama).
      if (body?.dry_run === true) dryRun = true;
    } catch (_) { /* body opsiyonel */ }

    const admin: SupabaseClient = createClient(supabaseUrl, serviceRoleKey);

    // ── 1) Push token'ı olan kullanıcılar ───────────────────────────────────
    // Token'ı olmayan kullanıcıyı analiz etmenin anlamı yok.
    const { data: tokenRows, error: tokenError } = await admin
      .from('user_push_tokens')
      .select('token, user_id, device_id, platform, updated_at');
    if (tokenError) throw new Error(`Push tokenlari alinamadi: ${tokenError.message}`);
    if (!tokenRows || tokenRows.length === 0) {
      return jsonResponse({ ok: true, reason: 'Kayitli push token yok.', sent: 0 });
    }

    // Cihaz başına TEK token — aynı telefona kopya push gitmesin.
    //
    // Gönderim döngüsü kullanıcının HER token'ına ayrı push atar. Aynı cihaz
    // zamanla birden çok token üretir (FCM rotasyonu: yeniden kurulum, veri
    // temizleme, güncelleme) ve eski satırlar tabloda kalırsa kullanıcı tek
    // sinyal için birden çok bildirim alır. Kullanıcının bildirdiği çoklanma
    // buydu; `collapseLotsToPositions` lot tarafını zaten çözmüştü.
    //
    // İstemci artık `device_id` yazıyor ve kendi eski satırlarını siliyor
    // (bkz. `upsertPushToken`), ama BU FİLTRE YİNE DE GEREKLİ:
    //   · eski sürümdeki istemciler `device_id` yazmıyor,
    //   · migration öncesi satırların `device_id`'si null,
    //   · kullanıcı güncellemeyi alana kadar çoklanma sürerdi.
    // Sunucu tarafı savunma, istemci sürümünden bağımsız çalışır.
    //
    // `device_id` null olan satırlar `platform` ile gruplanır: aynı kullanıcı
    // + aynı platform büyük olasılıkla aynı cihazdır. En TAZE token kazanır —
    // FCM rotasyonda eskisini geçersiz kılar.
    //
    // 0137 çoklu hesap: cihazın PASİF hesaplarının satırları da eklenir
    // (tablo boşken hiçbir şey değişmez); başlıklarında hesap adı olur.
    const ekSatirlar = await ekHesapSatirlari(admin);
    const ekEtiket = new Map<string, TokenRow>(
      ekSatirlar.map((r) => [`${r.user_id}|${r.token}`, r]),
    );
    const { tokensByUser, skipped: skippedStaleTokens } =
      dedupeTokensByDevice([...(tokenRows as TokenRow[]), ...ekSatirlar]);
    const userIds = [...tokensByUser.keys()];

    // ── 2) Varlıklar ────────────────────────────────────────────────────────
    // SATIŞ satırları da çekilir — netleme onlarsız yapılamaz. Sorgu
    // `kind='buy'` ile daraltılırsa tamamen satılmış pozisyon açık görünür.
    const { data: assetRows, error: assetError } = await admin
      .from('assets')
      .select(
        'id, user_id, name, ticker, type, is_manual_price, kind, quantity, sub_category, currency, added_date, ref_asset_id',
      )
      .in('user_id', userIds)
      // Silme fiziksel değil, damgalıdır (bkz. 0027_soft_delete_lots).
      // Bu filtre yokken kullanıcı SİLDİĞİ lot için sinyal bildirimi
      // almaya devam ediyordu.
      .is('deleted_at', null);
    if (assetError) throw new Error(`Varliklar alinamadi: ${assetError.message}`);

    // Net miktarı sıfıra inmiş pozisyonlar ELENİR.
    //
    // `assets` bir lot tablosudur ve satış alım satırını silmez; ikisi
    // netlenmeden "kind='buy'" filtresi "hâlâ sahibim" anlamına GELMEZ.
    // İstemci (`aggregatePositions`) net 0 pozisyonu portföyden düşürüyor,
    // sunucu düşürmüyordu → tamamen satılan hisse için push gelmeye devam
    // ediyordu (bkz. `_shared/positions.ts`).
    const acikLotlar = acikPozisyonLotlari((assetRows ?? []) as AssetRow[]);
    // Kaç alım lot'u SATIŞ ya da SİLME yüzünden elendi — teşhiste "neden bu
    // varlık için bildirim gelmiyor / hâlâ geliyor" sorusunun cevabı.
    const closedOrDeletedLots =
      (assetRows ?? []).filter((a: AssetRow) => (a.kind ?? 'buy') === 'buy')
        .length - acikLotlar.length;

    // Analiz edilebilir türler; manuel fiyatlılar için geçmiş yok. Hafta
    // sonu ve resmî tatilde kapalı piyasalar (hisse/fon/BES/eurobond)
    // atlanır: yeni bar yok (`piyasa_takvimi.ts`, 2026-10-21; tatil 29 Eki).
    const simdi = new Date();
    const assets = acikLotlar.filter((a: AssetRow) =>
      ANALYZABLE.has(a.type) && a.is_manual_price !== true &&
      !borsaKapaliGunMu(a.type, simdi)
    );

    if (assets.length === 0) {
      return jsonResponse({ ok: true, reason: 'Analiz edilecek varlik yok.', sent: 0 });
    }

    // ── 3) Tercihler ────────────────────────────────────────────────────────
    const { data: prefRows } = await admin
      .from('signal_preferences')
      .select('user_id, asset_type, threshold, indicators, neutral_push, signals_enabled, frequency, notify_hours, window_start, window_end, last_notified_at, parametreler')
      .in('user_id', userIds);

    const prefKey = (u: string, t: string) => `${u}|${t}`;
    const prefs = new Map<string, PrefRow>();
    for (const p of (prefRows ?? []) as PrefRow[]) {
      prefs.set(prefKey(p.user_id, p.asset_type), p);
    }

    // ── 4) Son sinyal durumu — de-dup için TEK sorguda ─────────────────────
    //
    // Eskiden de-dup döngü İÇİNDE varlık başına ayrı sorgu yapıyordu (N+1) ve
    // kontrol tüm ağır işten SONRA geliyordu. Artık durum önceden toplu
    // okunur; hem N+1 gider hem de kontrol erkene alınabilir.
    // ⚠️ Anahtar `<user_id>|<pozisyon anahtarı>`. 0062'den beri `asset_id`
    // sütunu POZİSYON anahtarı taşıyor (`pos:hisse|THYAO.IS`) ve o anahtar
    // kullanıcılar arasında ORTAK. Yalnızca `asset_id` ile anahtarlamak, aynı
    // hisseyi tutan iki kullanıcıdan birinin durumunu ötekinin üstüne yazardı:
    // A'ya gönderilmiş sinyal B'nin push'unu susturur.
    const lastSignalOf = new Map<string, string>();
    // De-dup'ın zaman ve güven hafızası (migration 0038). Cooldown, günlük
    // hatırlatma ve "güven sıçradı mı" kararları bunlardan hesaplanır.
    const lastNotifiedOf = new Map<string, Date>();
    const lastConfidenceOf = new Map<string, number>();
    {
      const { data: lastRows } = await admin
        .from('signal_state')
        .select('user_id, asset_id, signal, notified_at, confidence')
        .in('user_id', userIds);
      for (
        const r of (lastRows ?? []) as {
          user_id: string;
          asset_id: string;
          signal: string;
          notified_at: string | null;
          confidence: number | null;
        }[]
      ) {
        const k = signalStateKey(r.user_id, r.asset_id);
        lastSignalOf.set(k, r.signal);
        if (r.notified_at) {
          lastNotifiedOf.set(k, new Date(r.notified_at));
        }
        if (r.confidence != null) {
          lastConfidenceOf.set(k, Number(r.confidence));
        }
      }
    }

    // ── 3b) Sunucu Premium kapısı ───────────────────────────────────────────
    //
    // `premium_ayar.kapi_acik` (0116) paywall'la birlikte açılan SUNUCU
    // kapısı. Kapalıyken davranış birebir eskisi: herkes seçtiği sıklıkta
    // sinyal alır, ileri göstergeler hesaplanmaz. Açıkken kural
    // `bildirimKurali`: Premium her şeyi alır; ücretsiz kullanıcı yalnız
    // RSI/MACD/Bollinger'den, günde `SINYAL_UCRETSIZ_SLOT` (yoksa 1) tur.
    // Premium = `premium_mi_kullanici` ile aynı karar (hak satırı ya da admin).
    // Okunamazsa kapı uygulanmaz: abone olmuş birinin bildirimini yanlışlıkla
    // kesmek, ücretsiz birine bir tur fazla göndermekten pahalıdır.
    const { data: ayarSatiri, error: ayarHatasi } = await admin
      .from('premium_ayar')
      .select('kapi_acik')
      .eq('tek', true)
      .maybeSingle();
    if (ayarHatasi) {
      console.error('[analyze-signals] premium_ayar okunamadi, premium kapisi bu tur atlandi');
    }
    const kapiAcik = !ayarHatasi && ayarSatiri?.kapi_acik === true;
    const premiumKullanicilar = new Set<string>();
    let premiumOkundu = false;
    if (kapiAcik) {
      const simdi = Date.now();
      const [haklar, adminler] = await Promise.all([
        admin.from('premium_haklari').select('user_id, bitis').in('user_id', userIds),
        admin.from('push_admins').select('user_id').in('user_id', userIds),
      ]);
      if (haklar.error || adminler.error) {
        console.error('[analyze-signals] premium okunamadi, premium kapisi bu tur atlandi');
      } else {
        premiumOkundu = true;
        for (const h of (haklar.data ?? []) as { user_id: string; bitis: string | null }[]) {
          // Postgres zaman biçimi ISO dizgesiyle sözlük sırasında kıyaslanamaz
          // ("+00:00" ↔ "Z"); sayıya çevrilir.
          if (h.bitis === null || Date.parse(h.bitis) > simdi) premiumKullanicilar.add(h.user_id);
        }
        for (const a of (adminler.data ?? []) as { user_id: string }[]) {
          premiumKullanicilar.add(a.user_id);
        }
      }
    }
    const kapiUygulanir = kapiAcik && premiumOkundu;
    const ucretsizSlot = Number(Deno.env.get('SINYAL_UCRETSIZ_SLOT') ?? '1') || 1;
    /// Kullanıcı + tür için bu turun kuralı. Kapı uygulanmıyorsa eski davranış
    /// (seçilen göstergeler, ileri üçü yok, satırdaki periyotlar, sıklık aynen).
    const kuralOf = (userId: string, gostergeler: readonly string[]) =>
      kapiUygulanir
        ? bildirimKurali(gostergeler, premiumKullanicilar.has(userId), ucretsizSlot)
        : { gostergeler: [...gostergeler], ileri: false, parametre: true, slot: 0 };
    const gostergelerOf = (pref: PrefRow | undefined) =>
      pref?.indicators?.length ? pref.indicators : DEFAULT_INDICATORS;
    // Ücretsiz göstergesi olmayan (yalnız ileri göstergeleri seçmiş) ücretsiz
    // kullanıcı — teşhis sayacı.
    let skippedByPremiumGate = 0;

    const now = new Date();
    // Sıklık/pencere yüzünden atlananlar — teşhiste "neden gönderilmedi"
    // sorusunun cevabı. Bu sayaç olmadan sessiz atlama hata gibi görünür.
    let skippedByFrequency = 0;

    // ── 4b) Bu turda gerçekten analiz edilecek varlıklar ───────────────────
    //
    // YÜK AZALTMA: sıklık/pencere yüzünden sırası gelmemiş veya bildirimi
    // kapalı varlıkların fiyat geçmişi HİÇ ÇEKİLMEZ. Önceden tüm varlıkların
    // serisi yükleniyor, sonra döngüde atlanıyordu — saatbaşı çalışan cron'da
    // bu, çoğu tur boş yere yapılan iş demekti.
    const aktifAssets = assets.filter((a) => {
      const pref = prefs.get(prefKey(a.user_id, a.type));
      if (pref && !pref.signals_enabled) return false;
      const kural = kuralOf(a.user_id, gostergelerOf(pref));
      if (!kural) {
        skippedByPremiumGate++;
        return false;
      }
      // Kapı yalnız bu turun zamanlamasını kısar; tercih satırı değişmez.
      const zamanlama = kural.slot > 0 ? slotaSigdir(pref, kural.slot) : pref;
      if (!dryRun && !shouldNotifyNow(zamanlama, now)) {
        skippedByFrequency++;
        return false;
      }
      return true;
    });

    // ── 4c) Fiyat serileri — YALNIZCA aktif varlıkların sembolleri ─────────
    const symbolOf = new Map<string, string>(); // assetId → symbol
    const symbols = new Set<string>();
    for (const a of aktifAssets) {
      const sym = resolveSymbol(a.ticker ?? '', a.type);
      if (!sym) continue;
      symbolOf.set(a.id, sym);
      symbols.add(sym);
    }

    // ── 4d) Lot → pozisyon indirgemesi ────────────────────────────────────
    //
    // Aynı üründen birden çok kez alım yapıldıysa TEK bildirim gitmeli.
    // Bu satır olmadan döngü lot başına döner ve kullanıcı aynı varlık için
    // alım sayısı kadar kopya push alır (bkz. `collapseLotsToPositions`).
    const pozisyonlar = collapseLotsToPositions(
      aktifAssets,
      (a) => symbolOf.get(a.id),
    );
    // Kaç lot birleşti — teşhiste "neden beklediğimden az bildirim geldi"
    // sorusunun cevabı. Sıfırdan büyükse birleştirme fiilen çalışmıştır.
    const collapsedLots = aktifAssets.length - pozisyonlar.length;

    // Sinyal turu kısa önbellek ömrüyle okur: gün içi hareket görünmeli
    // (bkz. SINYAL_CACHE_TTL_MS).
    const histories = await loadPriceHistories(admin, symbols, SINYAL_CACHE_TTL_MS);

    // ── 5) Analiz + de-dup ──────────────────────────────────────────────────
    const accessToken = dryRun
      ? ''
      : await createAccessToken(JSON.parse(fcmServiceAccountJson) as ServiceAccount);

    let evaluated = 0;
    let passed = 0;
    let sent = 0;
    let failed = 0;
    // Sinyal değişmediği için atlananlar. Teşhiste "neden bildirim gelmedi"
    // sorusunun cevabı: hata değil, kasıtlı sessizlik.
    let skippedByDedup = 0;
    // Sıra gelen (user,type) çiftleri — gönderim sonrası last_notified_at
    // güncellenecek. Set: aynı türde birden çok varlık varsa tek yazım.
    const notifiedPrefKeys = new Set<string>();
    // Başarıyla push edilen sinyaller — döngü sonunda signal_state'e yazılır.
    // Anahtar yine `<user_id>|<pozisyon anahtarı>`: aynı turda iki kullanıcı
    // aynı pozisyon için push alırsa ikisinin de durumu yazılmalı.
    const sentSignalOf = new Map<
      string,
      { userId: string; posKey: string; signal: string; confidence: number }
    >();
    const preview: Array<Record<string, unknown>> = [];
    // FCM'in reddettiği gönderimlerin sebebi. `failed > 0` olduğunda
    // "neden" sorusunu log'a bakmadan cevaplayabilmek için yanıta eklenir.
    const errors: string[] = [];

    // `pozisyonlar`: signals_enabled ve sıklık/pencere filtresi YUKARIDA
    // uygulandı (fiyat çekiminden önce), ardından aynı ürünün lot'ları TEK
    // temsilciye indirgendi. Döngü lot başına DEĞİL pozisyon başına döner —
    // aksi halde birden çok alım yapılan varlık için kopya push gider.
    for (const asset of pozisyonlar) {
      const symbol = symbolOf.get(asset.id);
      if (!symbol) continue;
      const prices = histories.get(symbol);
      if (!prices || prices.length < MIN_POINTS) continue;

      const pref = prefs.get(prefKey(asset.user_id, asset.type));
      const threshold = pref?.threshold ?? DEFAULT_THRESHOLD;
      const kural = kuralOf(asset.user_id, gostergelerOf(pref));
      if (!kural) continue;
      const neutralPush = pref?.neutral_push ?? false;
      // De-dup hafızası POZİSYON anahtarıyla (bkz. `positionKeyOf`).
      const posKey = positionKeyOf(asset);
      const durumAnahtari = signalStateKey(asset.user_id, posKey);
      const oncekiSinyal = lastSignalOf.get(durumAnahtari);

      // Kural (`bildirimKurali`): Premium'da ileri göstergeler ve periyotlar
      // (0142) uygulanır; ücretsizde üç gösterge, varsayılan periyot. Kapı
      // kapalıyken ileri üçü yok, satırdaki periyot (yalnız admin/Premium
      // istemci yazar) uygulanır.
      const inds = analyze(
        prices,
        analizTuru(asset.type),
        kural.gostergeler,
        kural.ileri,
        kural.parametre ? pref?.parametreler ?? null : null,
      );
      if (inds.length === 0) continue;

      evaluated++;
      const summary = summarize(inds);

      if (summary.signal === 'neutral' && !neutralPush) continue;
      if (summary.confidence < threshold) continue;
      passed++;

      // De-dup: üç mekanizma birlikte (bkz. `shouldSendSignal`).
      //   · aynı sinyal art arda bildirilmez,
      //   · değişse bile cooldown içinde bildirilmez (zıplama bastırma),
      //   · değişmese bile 24 saatte bir hatırlatılır ya da güven sıçradıysa
      //     yeniden bildirilir.
      //
      // Durum `signal_state`'ten toplu okundu (döngü içinde sorgu YOK).
      if (
        !shouldSendSignal(oncekiSinyal, summary.signal, {
          oncekiGuven: lastConfidenceOf.get(durumAnahtari) ?? null,
          yeniGuven: summary.confidence,
          sonBildirim: lastNotifiedOf.get(durumAnahtari) ?? null,
          simdi: now,
        })
      ) {
        skippedByDedup++;
        continue;
      }

      const { title, body } = buildMessage(
        asset.name,
        summary.signal,
        summary.buyCount,
        summary.sellCount,
        asset.ticker,
        {
          toplam: summary.toplam,
          donus: summary.donus,
          // Yöne oy veren göstergeler; özetin saydığıyla aynı küme
          // (Stokastik varken W%R çift sayılmaz).
          adlar: inds
            .filter((i) => i.signal === summary.signal)
            .filter((i) =>
              !(i.id === 'williams_r' && inds.some((x) => x.id === 'stochastic'))
            )
            .map((i) => i.name),
        },
      );

      // dry-run: HİÇBİR yan etki bırakma.
      //
      // Önceden geçmiş kaydı bu kontrolden önce yazılıyordu; dry-run kendi
      // yazdığı satır yüzünden bir sonraki GERÇEK çağrıda de-dup'a takılıyor
      // ve push hiç gitmiyordu ("passed_threshold: 1, sent: 0"). Prova,
      // provası olduğu şeyi bozmamalı.
      if (dryRun) {
        preview.push({
          user: asset.user_id.slice(0, 8),
          asset: asset.name,
          signal: summary.signal,
          confidence: Math.round(summary.confidence),
          threshold,
          title,
        });
        sent++;
        continue;
      }

      // Geçmişe yaz (uygulama içi bildirim listesi bunu okur).
      const { error: insertError } = await admin
        .from('signal_notifications')
        .insert({
          user_id: asset.user_id,
          asset_id: asset.id,
          asset_name: asset.name,
          asset_ticker: asset.ticker,
          asset_type: asset.type,
          signal: summary.signal,
          buy_count: summary.buyCount,
          sell_count: summary.sellCount,
          confidence: summary.confidence,
        });
      if (insertError) { failed++; continue; }

      // NOT: Burada eskiden `if (summary.signal === 'neutral') continue;`
      // vardı — nötr sinyal geçmişe yazılıp push HİÇ gönderilmiyordu.
      // Ama nötr sinyal bu noktaya ancak kullanıcı "Nötr sinyalleri de
      // bildir" ayarını AÇTIYSA gelebilir (bkz. yukarıdaki `neutralPush`
      // kontrolü); açıkça bildirim isteyen kullanıcıya bildirim gitmemesi
      // ayarın verdiği sözü tutmamaktı. Belirtisi: cron çıktısında
      // "passed_threshold: 1, sent: 0, failed: 0" — hata yok, gönderim de yok.
      // İstemci tarafı (signal_provider.dart) zaten böyle bir engel koymuyor;
      // iki taraf bu değişiklikle aynı davranıyor.

      // iOS rozeti: okunmamış sinyal adedi. Yeni satır yukarıda eklendiği
      // için bu sayım onu da kapsar. Sayım başarısız olursa rozet
      // gönderilmez (0) — yanlış sayı göstermektense hiç göstermemek yeğdir.
      let unreadBadge = 0;
      try {
        const { count } = await admin
          .from('signal_notifications')
          .select('id', { count: 'exact', head: true })
          .eq('user_id', asset.user_id)
          .is('dismissed_at', null);
        unreadBadge = count ?? 0;
      } catch (_) { /* yut — rozet ikincil */ }

      for (const token of tokensByUser.get(asset.user_id) ?? []) {
        const r = await sendFcmNotification({
          accessToken,
          projectId: fcmProjectId,
          token,
          title,
          body,
          channelId: 'signal_channel',
          data: { type: 'signal_alert', asset_id: asset.id },
          // Sinyal acil: yüksek öncelik + APNs 10; rozet okunmamış sayısı.
          priority: 'high',
          badge: unreadBadge,
          hesap: (() => {
            const ek = ekEtiket.get(`${asset.user_id}|${token}`);
            return ek ? ekHesap(ek) : undefined;
          })(),
        });
        if (r.ok) {
          sent++;
          // Periyodik sıklık bu damgaya bakar; yazılmazsa "hiç
          // gönderilmemiş" sanılır ve her turda tekrar gönderilir.
          notifiedPrefKeys.add(prefKey(asset.user_id, asset.type));
          // De-dup durumu: yalnızca gönderim BAŞARILI olduğunda güncellenir.
          // Başarısız gönderimde yazılsaydı, kullanıcıya ulaşmamış bir sinyal
          // bir sonraki turu bloklardı.
          sentSignalOf.set(durumAnahtari, {
            userId: asset.user_id,
            posKey,
            signal: summary.signal,
            confidence: summary.confidence,
          });
        } else {
          failed++;
          // Ham FCM gövdesi yalnızca günlüğe; yanıta kısa kod (2026-09-23
          // denetimi L2). Tam yanıt uzun olabildiği için günlükte de kırpılır.
          console.error('[analyze-signals] FCM gonderimi basarisiz:', r.rawText.slice(0, 500));
          if (errors.length < 5) {
            errors.push(`fcm: ${r.hataKodu}`);
          }
          if (r.shouldDeleteToken) {
            try {
              await admin.from('user_push_tokens').delete().eq('token', token);
            } catch (_) { /* yut */ }
          }
        }
      }
    }

    // Gönderim yapılan (kullanıcı, tür) çiftleri için sıklık damgasını
    // güncelle. Tercih satırı YOKSA upsert ile oluşturulur: kullanıcı hiç
    // ayara girmemiş olabilir ve o durumda damga tutulacak yer olmazdı —
    // periyodik sıklık her turda yeniden tetiklenirdi.
    // De-dup durumunu yaz. Bu olmadan aynı sinyal her turda yeniden
    // gönderilir — istenen "sinyal değişince bildir" davranışı bozulur.
    if (!dryRun && sentSignalOf.size > 0) {
      const stamp = now.toISOString();
      for (const v of sentSignalOf.values()) {
        try {
          await admin.rpc('touch_signal_state', {
            p_user_id: v.userId,
            // 0062'den beri pozisyon anahtarı; sütun adı tarihî.
            p_asset_id: v.posKey,
            p_signal: v.signal,
            p_at: stamp,
            // De-dup hafızası: cooldown/hatırlatma bu damgadan, "güven
            // sıçradı mı" kararı bu değerden hesaplanır (migration 0038).
            p_confidence: v.confidence,
          });
        } catch (_) { /* yut — bir sonraki turda telafi edilir */ }
      }
    }

    if (!dryRun && notifiedPrefKeys.size > 0) {
      const stamp = now.toISOString();
      for (const k of notifiedPrefKeys) {
        const [user_id, asset_type] = k.split('|');
        try {
          // RPC kullanılır çünkü düz upsert, var olan satırın
          // threshold/indicators alanlarını varsayılana döndürürdü.
          await admin.rpc('touch_signal_notified', {
            p_user_id: user_id,
            p_asset_type: asset_type,
            p_at: stamp,
          });
        } catch (_) { /* yut — bir sonraki turda telafi edilir */ }
      }
    }

    return jsonResponse({
      ok: true,
      slot,
      dry_run: dryRun,
      tr_hour: istanbulHour(now),
      skipped_by_frequency: skippedByFrequency,
      skipped_by_dedup: skippedByDedup,
      // Yalnız Premium kapısının eldiği lotlar (`premium_ayar.kapi_acik`).
      skipped_by_premium_gate: skippedByPremiumGate,
      users: userIds.length,
      assets: assets.length,
      // Satış ya da silme ile kapanmış pozisyonların elenen alım lot'ları.
      // >0 ise kullanıcı artık sahip OLMADIĞI varlık için push ALMAMIŞTIR.
      closed_or_deleted_lots: closedOrDeletedLots,
      // Aynı ürünün fazladan lot'ları (birleştirilenler). >0 ise kullanıcı
      // o varlıktan birden çok kez alım yapmış ve tek bildirim gitmiştir.
      collapsed_lots: collapsedLots,
      positions: pozisyonlar.length,
      // Cihaz başına elenen bayat token sayısı. >0 ise kullanıcı aynı
      // telefonda kopya bildirim ALMAMIŞTIR (bkz. `enTazeToken`).
      skipped_stale_tokens: skippedStaleTokens,
      symbols: symbols.size,
      histories: histories.size,
      evaluated,
      passed_threshold: passed,
      sent,
      failed,
      ...(errors.length > 0 ? { errors } : {}),
      ...(dryRun ? { preview } : {}),
    });
  } catch (error) {
    // Ayrıntı yalnızca günlüğe: yanıtta `error.message` dönmek tablo/sütun
    // ve secret adlarını sızdırır (CLAUDE.md sunucu kuralı, 2026-09-23 denetimi L2).
    console.error('[analyze-signals] hata:', error);
    return jsonResponse({ error: 'Sinyal analizi basarisiz.' }, 500);
  }
});
