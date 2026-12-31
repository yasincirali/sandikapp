# calendar-nudge — TÜİK Enflasyon Günü

Her ayın 3'ünde TR 10:15'te, TÜİK enflasyonu açıkladıktan sonra tek bildirim.

## Neden uydurma bir hatırlatma değil

"sandık'ı açmayı unutma" tipi bir bildirim bilgi taşımaz ve kullanıcı üç
tekrarda kapatır. Buradaki tetikleyici ise ülkenin **zaten baktığı** bir an:
o sabah Türkiye'de milyonlarca kişi "ne kadar oldu?" diye bakıyor. Bildirim
o merakı karşılıyor, üretmiyor.

## İkinci an: yıl sonu özeti (0087)

26 Aralık 20:00 TR'de `trigger_calendar_nudge_yil_sonu()` aynı fonksiyonu
`{"occasion":"year_end_recap"}` gövdesiyle çağırır: "<yıl> sandık Özetin
hazır". Yalnız özeti Profil'de çıkacak kullanıcılara (`_shared/yil_ozeti_kosulu.ts`,
istemcideki `RecapData.isMeaningful` ile aynı kural), TR tarihi
`RecapService.isYearlyWindow` penceresindeyken (26 Aralık – 10 Ocak) gider;
`calendar_nudge_log(occasion='year_end_recap', period='<yıl>-12-01')` ikinci
gönderimi önler. Push'a dokunmak Profil sekmesini (özet afişi) açar. Gövdesiz
çağrı eskisi gibi TÜFE günüdür.

## Yıl kapanışı (0191)

31 Aralık 20:00 TR'de `trigger_calendar_nudge_yil_kapanisi()` aynı fonksiyonu
`{"occasion":"year_end_report"}` gövdesiyle çağırır. Hedef ve pencere 26 Aralık
anıyla aynı; metin kişiye göre: Premium hakkı sürene "<yıl> yıllık raporun
hazır", ücretsize "<yıl> özetin hazır" + "yıllık rapor Premium'da" (deneme
vaadi yok). Defter satırı `year_end_report` (26 Aralık'tan ayrı); push
verisindeki occasion `year_end_recap` kalır ki eski build'ler de Profil'e gitsin.
Deneme: `{"occasion":"year_end_report","dry_run":true}` pencere içinde
`would_send` (cihaz), `kisi` ve `premium` sayısını döner.

## Mevduat vadesi doldu (0174)

Her gün 09:30 TR'de `trigger_calendar_nudge_mevduat_vade()` aynı fonksiyonu
`{"occasion":"deposit_matured"}` ile çağırır. Hedef: açık (`kapandi` boş)
mevduat sözleşmesinin **son** dönemi, `vade_sonu` bugün ya da dün (TR).
Kullanıcı başına tek push ("Mevduatının vadesi doldu"), tutar/faiz yok.
`mevduat_vade_bildirim_log(donem_id)` aynı dönemin ikinci push'unu önler;
sessiz saatler ve `brief_channel` diğer anlarla aynı. Dokunuş Portföy
sekmesini açar; eski build uygulamayı yalnız açar.

## Kişiselleştirme neden yok

Bildirim **ulusal** rakamı taşır ("Enflasyon aylık %2,49 · yıllık %40,12"),
kullanıcının kendi reel getirisini değil. Kişiye özel hesap sunucuda yok
(portföy getirisi için canlı kur ve tüm geçmiş gerekir) ve uydurulmuş bir
sayı göndermektense kullanıcıyı uygulamadaki gerçek hesaba çağırmak doğru.
Reel getiri rozeti o açtığında zaten karşılıyor.

## Veri yoksa bildirim yok

`inflation_index` boşsa ya da **beklenen ayın satırı henüz girilmemişse**
fonksiyon sessizce hiçbir şey göndermez. Cron her ayın 3'ünde koşuyor ama
endeks elle dolduruluyor; eski bir rakamı "açıklandı" diye göndermek yanlış
olurdu.

Bkz. `YAPMAN_GEREKENLER.md` → "TÜFE endeksi".

## Bilinen açık

Veri 3'ünde girilmezse o ayın kancası kaçar. Yeniden deneme cron'u yazıldı
ama **kapalı bırakıldı**: gönderim defteri olmadan, veri zamanında
girildiğinde iki bildirim giderdi. Kaçırılan bir kanca, çift bildirimden
ucuz. Bkz. `TECHNICAL_DEBT.md`.

## Secret'lar

`FCM_PROJECT_ID`, `FCM_SERVICE_ACCOUNT_JSON` (diğer fonksiyonlarla aynı) ve
`CALENDAR_NUDGE_CRON_SECRET` (Vault'taki `calendar_nudge_cron_secret` ile
birebir aynı).

⚠️ Cron secret'ı **`x-cron-secret`** header'ında taşınır, `Authorization`'da
DEĞİL — oraya konulduğunda API gateway isteği fonksiyona hiç ulaştırmadan
401 döndürür ve arıza sessiz olur. Bkz.
[`_shared/CRON_AUTH.md`](../_shared/CRON_AUTH.md).

## Kurulum ve doğrulama

```bash
supabase functions deploy calendar-nudge
supabase secrets set CALENDAR_NUDGE_CRON_SECRET="<uzun-rastgele>"
# Vault → calendar_nudge_cron_secret = aynı string
# Migration: supabase/migrations/0048_calendar_nudge.sql

curl -X POST "https://<proje>.supabase.co/functions/v1/calendar-nudge" \
  -H "Authorization: Bearer $SERVICE_ROLE_KEY" \
  -H "x-cron-secret: $CALENDAR_NUDGE_CRON_SECRET" \
  -H "Content-Type: application/json" -d '{"dry_run": true}'

deno test supabase/tests/calendar_nudge_test.ts
```
