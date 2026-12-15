# sandık — Senin Yapman Gerekenler (Detaylı Rehber)

**Tarih:** 2026-05-11 · **Son ek:** 2026-10-10 (çoklu hesap + hesaplar arası geçiş, 0137, bayrak `coklu_hesap`; ortak hangi portföyleri görür, 0135; çoklu portföy, 0133, bayrak `coklu_portfoy`; Fon X-Ray, 0131/0132, Koşullar 1.8, 0134; olgun Premium seti, Koşullar 1.7, 0130; video anlatım kuralları + EMA Lightning + HeyGen MCP); 2026-10-09 (göz alıcılık paketi A, tek bayrak `goz_alici`); 2026-10-08 (yasal metin 1.8, 0127; ücretsiz sınırlar 7/3/tek sinyal varlığı, 0126; sadeleştirme kalanları + bulut MCP/skill kurulumu, PR #110); 2026-10-05 (okuma sadeleştirme — belgeler 1.4 + kutu 1.1, 0109 geçici numara; balina radarı 0106–0108; saklama süreleri + belgeler 1.3, 0105; bayrak temizliği — 15 sadeleştirme bayrağı koddan kalktı, Console'dan kapatılamaz); önce 2026-10-03 (hafta sonu GÜNLÜK yurt içi seri, 0101; kilit ekranı dakikalık = Performans GÜNLÜK, 0100; kod e-postası alan adı/SPF-DKIM; Tek aktif cihaz 0098 — şablon + muafiyet + dağıtım); önce: 2026-10-02 (müşteri testi düzeltmeleri; önce: 2026-10-01 gece (Yarış/Zirve TWR — 0095 iki sunucuda; Frankfurt eşlendi: 0092–0094; önce: BES otomatik, Zirve açık rıza, halka arz otomasyonu, ekstre motoru))

> **Dağıtım durumu 2026-10-10:** 0130–0134 ve `analyze-signals`, `fon-dagilim`, `fon-kalem-raporu` iki sunucuda BEKLİYOR (dry_run 38020117037 planı; bkz. "Tek PR … ORTAK SIRA"). Aşağıdaki 2026-10-09 notu o günün durumudur.
>
> **Dağıtım durumu 2026-10-09 (Claude, dry_run 37845572925):** iki sunucuda bekleyen migration YOK ("Remote database is up to date"), tüm fonksiyonlar 08.10 run 37805378394 ile ikisine gitti, ŞEMA EŞİT; `eurobond_fiyat` 37 satır. Aşağıdaki Supabase deploy kutuları buna göre işaretlendi; Remote Config anahtarları hâlâ Console'da oluşturulmayı bekliyor.
> **📱 Android/Play tarafı için güncel dosya:**
> [`PLAY_STORE_YAYIN_REHBERI.md`](PLAY_STORE_YAYIN_REHBERI.md) (2026-09-05).
> Aşağıdaki §4 (keystore) ve §6 (Play Console) bölümleri 2026-05 tarihli;
> Play'in kuralları o tarihten sonra değişti (targetSdk 36, 16 KB sayfa
> boyutu, finansal özellik beyanı, geliştirici doğrulama). Çakışma olursa
> yeni rehber geçerlidir.


## ⏳ 2026-12-15 Kayıt hunisi panele yeniden yazsın: tek anahtar, sen

Paneldeki kayıt hunisi 20 Ekim'den beri boş. Sebep kod değil: sunucuya
gönderim Remote Config `kayit_hunisi` arkasında ve bu anahtar mağaza
sürümünde kapalı (8 Ekim kurulumu: varsayılan `false`, yalnız TestFlight
koşulunda `true`). 15 Aralık edge loglarında son 24 saatte tek bir
`huni_kaydet` çağrısı yok. Tablodaki 8-13 Ekim verisinin çoğu (39 kurulumun
33'ü) TestFlight derlemelerinden: her biri ayrı derlemede tek kurulum,
formda bitiyor. "38 kişi forma geldi, 6'sı ilerledi" gerçek bir düşüş değil.

- [ ] Firebase Console › Remote Config › `kayit_hunisi` → varsayılan değer
      `true` › Yayınla. Kapalıyken cihazlarda bekleyen adımlar açılınca
      gider; bu PR'la 7 günden eski olanlar atılır (yanlış tarih yazılmasın).
      PR birleşmeden açarsan eski sürümler bekleyenleri "7 gün önce"
      damgasıyla bir kez yazar: açılış gününden önceki 7 günü yok say.
- [ ] Bir hafta sonra panelde Kayıt hunisi'ne bak. TestFlight koşulunda
      anahtar zaten açık olduğu için TestFlight kurulumları da yazar;
      formda biten tekil iOS kurulumları büyük ihtimalle onlardır.

## ⏳ 2026-12-12 Görünürlük paketi 5 (yasin "Hepsini yap")

1. **Play metni (sürümsüz, Console'a gir):** Play Console › Sandık › Mağazada varlık › Ana mağaza girişi.
   - Kısa açıklama (79/80): `Portföy takibi: hisse, fon, altın, döviz tek ekranda. Enflasyonu geçiyor musun?`
   - Tam açıklama: `store_listing/tr-TR/full_description.txt` (3995/4000; yeni satır "Yıl sonu özeti: enflasyonla kıyas, en iyi varlığın").
   CI bu metni Play'e göndermez; elle girilir.

## ⏳ 2026-12-11 Görünürlük paketi 4 (yasin "Hepsini yap")

1. **App Store promosyon metni (Aralık):** ASC › Sandık › iOS sürümü › Türkçe › Promosyon Metni. Sürüm göndermeden
   değişir, hemen yayına girer. Şimdiki metni (altın/döviz %2 alarmı) bir kenara kaydet, 11 Ocak'ta geri koy.
   Yeni metin (134/170 karakter):
   `Yıl sonu özetin 26 Aralık'ta hazır: portföyün enflasyonu geçti mi, en iyi varlığın hangisi. Premium yıllık planda 7 gün ücretsiz dene.`
2. **Ocak etkinliklerini incelemeye gönder (21 Aralık'tan önce):** ASC › In-App Events › "Enflasyon günü" (4-8 Ocak) ve
   "Hedef 2027" taslaklarını aç, görselleri kontrol et, Submit for Review. Apple incelemesi birkaç gün sürebilir; 21 Aralık
   yayın başlangıcı. Gönderilmezse Ocak'ta aramada etkinliğimiz olmaz.
3. **Bilgi:** örnek portföyde (hesapsız deneme) Premium kilidine dokunan artık satın alma ekranına değil "hesap oluştur"
   sayfasına gider; önce hesapsız satın alma mağazaya hesaba bağlanmadan gidebiliyordu. Senin adımın yok.

## ⏳ 2026-12-10 Görünürlük paketi 3 (yasin "Hepsini yap")

1. **App Store "Diller" satırı:** uygulamaya Türkçe ve İngilizce dil klasörleri eklendi. Satır bir sonraki
   mağaza sürümüyle "Türkçe, İngilizce" olur; senin elle yapacağın bir şey yok. Yayından sonra telefonda bak.
2. **15 Aralık GA4 tablosu:** her zamanki "Ekran istatistiği (GA4)" tablosuna şu dört satırı da ekle (7 ve 30 gün):
   - `push_permission` olayında izin verenlerin oranı (izin verildi / soruldu)
   - `sign_up` yapanlardan aynı gün ya da 7 gün içinde `asset_added` yapanların oranı (aktivasyon)
   - `review_prompt` olayının Android'deki sayısı (iOS'tan ayrı)
   - `premium_gate_shown` olayına ulaşan kullanıcı sayısı ve aynı dönemdeki aktif kullanıcı sayısı
   Ayrıca yeni olay `premium_paywall_neden` (parametre `neden`: fiyat / gerek_yok / sonra) birikmeye başlar;
   ilk okuma sürüm yayınlandıktan 2 hafta sonra.

## ⏳ 2026-12-09 Görünürlük paketi 2: mağazada senin adımların (yasin "Hepsini yap")

Sabah özeti `/mnt/project-files/sandik-gorunurluk/sabah/2026-12-09.md`.

1. **Play metni (Play Console > Ana mağaza girişi, hemen).** Kısa açıklama
   `store_listing/tr-TR/short_description.txt` (77/80, "takibi" fiili eklendi); tam açıklama
   `store_listing/tr-TR/full_description.txt` (3.942/4.000: ilk paragrafta "hesap açmadan örnek
   portföye göz at", Premium bölümünde AI yorumu ve yıllık rapor başta). 7 Ara'daki 3. maddenin yerine geçer.
2. **ASC, sonraki sürümle: tek sayfa** `store_listing/ios/ASO_2026_12.md`. TR açıklama, en-US anahtar
   kelimeler (`takibi,halka,arz` çıkar, `dividend,gold` girer, 97/100 bayt), en-US alt başlık
   `Gold, FX, Crypto, BIST, CPI` ve 7 Ara'daki en-GB maddesi. Satırları girince kutuyu işaretle.
3. **Ocak "Enflasyon günü" etkinliği.** PR birleşince Claude Actions > "App Store etkinlikleri (taslak)"
   işini `uygula` ile çalıştırır: `enflasyon-gunu-2027-01` ASC'de TASLAK olarak kurulur (4-8 Ocak, metin gün söylemiyor: "bu hafta").
   Görsel Kasım/Aralık'takiyle aynı. 21 Aralık'tan önce Submit for Review.
4. **GA4, 15 Aralık tablosu: platforma göre.** Reklam öncesi/sırası tablosunu (sign_up, demo_converted,
   paywall açılışı) iOS ve Android ayrı ver. Apple Ads yalnız iOS'ta; Android karşılaştırma grubu olur.
5. **Hatırlatma (7 Ara #5):** 8 Ara'daki koşu `HUNI|yetki` bastı; görünürlük hunisi için Admin rollü ASC anahtarı gerekiyor.

Bilgi: haftalık Play özeti "kurulum 0, raporlu gün 0/7" bastı. Artık hangi aylık dosyanın bulunduğunu
ve dosyadaki son günü de yazıyor; gelecek pazartesi sorun kovada mı, gecikmede mi görünecek.

## ⏳ 2026-12-07 Görünürlük paketi: mağazada senin dört adımın (yasin "hepsini yap")

Görünürlük turu sabah özeti (`/mnt/project-files/sandik-gorunurluk/sabah/2026-12-07.md`).
Kod/metin tarafı bu PR'da; mağaza alanlarına yalnız sen yazarsın.

1. **İngilizce (Birleşik Krallık) yerelleştirmesi (ASC, sonraki sürümle).** App Store Connect >
   Uygulama > sağ üstte dil > "English (U.K.)" ekle. Alanlar `store_listing/ios/en-GB/`:
   Ad = en-US ile aynı; Alt başlık `subtitle.txt`; Anahtar kelimeler `keywords.txt` (100 bayt);
   açıklama ve tanıtım metni `store_listing/ios/en/`'den kopya. Neden: Türkiye vitrini bu dili de
   arıyor; 30 Kasım'da çıkan mevduat, bes, birikim, gümüş, çeyrek geri gelir, mevcut alanlar değişmez.
2. **Yeni ekran görüntüleri (ASC, sürümsüz değişebilir).** İlk üç karenin alt satırı "portföy takibi",
   "hisse takibi" taşıyor. Dosyalar `/mnt/project-files/sandik-gorunurluk/ekran-goruntuleri/`
   (6.9" ve 6.5"). Sıra aynı, yalnız alt satırlar değişti.
3. **Play tam açıklaması (Play Console > Mağaza girişi).** `store_listing/tr-TR/full_description.txt`
   (3.991/4.000 karakter): ilk paragraf "hisse takibi, fon takibi, altın takibi…" ile başlıyor.
4. **ASC kampanya jetonu (`pt`) — tek seferlik.** ASC > Uygulama Analizi > Kampanyalar > "Kampanya
   bağlantısı oluştur"; çıkan bağlantıdaki `pt=` sayısını bana yaz (gizli değil). `docs/indir/`
   kapısı onu boşken iOS kampanyasını saymıyor: paylaşım ve web'in getirdiği iOS indirmesi bugün görünmüyor.
5. **Görünürlük hunisi anahtarı (gerekirse).** "Mağaza özeti" iş akışının `huni` işi Pazartesi
   "HUNI|yetki" basarsa: ASC > Kullanıcılar ve Erişim > Entegrasyonlar > Admin rollü yeni anahtar,
   `ASC_SATIS_*` yerine ya da yeni secret olarak. Apple Analytics raporu için istenen rol bu.

Bilgi: web sitesi ve `/indir/` kapısı Android ziyaretçiye artık Play'i açıyor (eskiden "yakında,
bekleme listesi" yazıyordu). Yıl sonu etkinliği görselleri `/mnt/project-files/sandik-gorunurluk/in-app-event/`.

## ⏳ 2026-11-26 Saatli fiyat bildirimi (0188 + `saatli-bildirim`) — dağıtım sırası
Premium "Saatli bildirim": kullanıcının seçtiği saatlerde (varlık başına 5 saat, en çok 5 varlık) fiyat push'u.
1. **Migration 0188** Frankfurt'a (`supabase-deploy.yml`). Yalnız ekler: iki tablo, kapı fonksiyonları, tetikleyici, `app_notifications` CHECK genişlemesi, `saatli-bildirim` cron'u (`*/15 * * * *`).
2. **Fonksiyon `saatli-bildirim`** aynı dağıtımda (`functions: saatli-bildirim` ya da `all`). Yeni secret YOK: `PRICE_ALERTS_CRON_SECRET` / Vault `price_alerts_cron_secret` paylaşılır. Fonksiyon migration'dan önce giderse tablo yok der ve boş döner; migration fonksiyondan önce giderse cron 15 dakikada bir 404 alır (zararsız, `net._http_response`'ta görünür).
3. **Sıra önemsiz, eski build etkilenmez:** uygulama tabloyu bulamazsa bölümü, zil menüsünü ve Ayarlar satırını hiç göstermez. Migration canlıya gidince yeni build'de Premium kullanıcı görür (paywall kapalıyken yalnız admin).
4. Doğrulama: `select count(*) from saatli_bildirimler;` ve 15 dk sonra `net._http_response`'ta `saatli-bildirim` için 200. Elle deneme: fonksiyonu `{"dry_run": true}` gövdesiyle çağır.
5. Açık kararlar (tasarım "Kararlar"): ücretsiz tadımlık YOK, hızlı alarm turuna dokunulmadı, günlük push tavanı EKLENMEDİ — istersen ayrı iş.

## ⏳ 2026-11-23 Mağaza açıklamasında "sınırsız sinyal bildirimi" (sen, sonraki mağaza gönderiminde)
Uygulama içi metin düzeltildi (müşteri turu 18): Premium sinyal bildirimi **saatlik** (10:00-18:00 arası en fazla günde 9 tur), sınırsız değil.
Mağaza metni hâlâ eski: `store_listing/ios/tr/description.txt:45` "sınırsız sinyal bildirimi", `store_listing/ios/en/description.txt:45` "unlimited signal alerts".
Sonraki App Store gönderiminde "saatlik sinyal bildirimi" / "hourly signal alerts" yap (Play açıklamasında da aynı satır varsa onu da).

## ⏳ 2026-11-20 Aylık rapora "geçmişte kaç kez oldu" ölçümü (`analiz-hazirla`)

Aylık varlık raporu artık "önceki 12 dönemde 2 kez" gibi bir sayım da
taşıyabilir: bu ayki değişim kadar ya da daha büyük bir hareket, önceki
dönemlerin kaçında görüldü. Yalnız sunucu; migration yok, uygulama build'i
beklemez (eski sürüm yeni ölçümü kanıt çipi olarak kendiliğinden çizer).
Not Premium içeriğidir; ücretsiz hesap görmez.

- [ ] PR birleşince Actions › **Supabase deploy** (main, hedef `frankfurt`,
      migrations: false, functions: `analiz-hazirla`). "Supabase deploy" dersen
      Claude tetikler. İlk etkisi 1 Aralık 06:00 aylık koşusunda görünür.
- [ ] 1 Aralık sonrası kontrol:
      `select ticker, girdi->'olcumler' @> '[{"anahtar":"benzer_hareket"}]' as var from varlik_analizi where tur = 'aylik' order by donem desc limit 30;`
      ve reddedilen not artmış mı: `select durum, count(*) from varlik_analizi where tur = 'aylik' group by 1;`

## ⏳ 2026-11-20 Kayıt hunisi ölçümü: iki hafta sonra tek bakış, sen

23 Eki–19 Kas: kayıt ekranını 267 kişi açtı, 194'ü demodan "Hesap oluştur"la
geldi; GA'da kayıt sayısı hiç yoktu (`sign_up` gönderilmiyordu). Bu sürümden
sonra kayıt formunun her adımı ayrı olay adıyla gider; Pazartesi "Ekran
istatistiği (GA4)" raporunda "Kayıt hunisi" tablosu da çıkar.

- [ ] **~4 Aralık:** analytics.google.com › Raporlar › Etkileşim ›
      Etkinlikler (son 14 gün) CSV'sini gönder ya da Pazartesi raporuna bak.
      Okuma sırası: `kayit_basladi` → `kayit_onay_uyari` / `kayit_onay_riza`
      (metnin kutusu işaretlendi; `kayit_metin_*` = metni açıp okudu) → `kayit_kutu` →
      `kayit_istek` (`kayit_eksik_*` = düğmeye eksikle bastı; son ek hangi
      alan) → `sign_up`. En çok düşen adım düzeltilecek yerdir.
- [ ] (İsteğe bağlı, 1 dk) Hata nedenini görmek için Yönetici › Özel
      tanımlar › Özel boyut oluştur: `asama` ve `kod` (kapsam Etkinlik).
      Geriye dönük değildir, erken açmak iyi.

## ⏳ 2026-11-19 Haftalık ekran istatistiği (GA4) için üç adım, sen

Pazartesi 10:30'da "Ekran istatistiği (GA4)" işi ekran, `ozellik_kullanildi`
ve `widget_tapped` kırılımını son 7/30 gün için basar (işin Summary sayfası).
Yeni anahtar gerekmez: Play'e yükleme yapan hizmet hesabı kullanılır.

- [ ] **API'yi aç:** console.cloud.google.com › üstten Play hizmet hesabının
      projesini seç › APIs & Services › Library › "Google Analytics Data API"
      › Enable.
- [ ] **Yetki ver:** analytics.google.com › sol alt Yönetici (dişli) › mülk
      sütununda sandık › Mülk erişim yönetimi › sağ üst + › Kullanıcı ekle ›
      hizmet hesabının e-postası (…@….iam.gserviceaccount.com; Play Console ›
      Kullanıcılar ve izinler'de görünür) › rol **Görüntüleyici** › bildirim
      e-postası kutusunu kaldır › Ekle.
- [ ] **Mülk kimliği:** aynı Yönetici › Mülk ayrıntıları › sağ üstteki
      sayısal "Mülk kimliği"ni kopyala › GitHub › sandikapp › Settings ›
      Secrets and variables › Actions › New repository secret › ad
      `GA4_PROPERTY_ID`.
- [ ] Denemek için Actions › "Ekran istatistiği (GA4)" › Run workflow.
      Kırmızı yanar ve logda `HTTP 403 PERMISSION_DENIED` yazarsa ilk iki
      adımdan biri eksiktir (izin birkaç dakikada işler).

## ⏳ 2026-11-14 Kayıt e-posta kapısını aç (tek adım, sen)

0185 Frankfurt'a dağıtıldıktan sonra: Supabase panel › Authentication ›
Hooks › **Before User Created** › Add hook › tür **Postgres** › şema
`public`, fonksiyon `hook_before_user_created` › Create/Enable.

- [ ] Açıldı. Denemek için uygulamada `deneme@gmail.con` ile kayıt ol:
      "E-posta adresi geçersiz. Yazımını kontrol et." görmelisin, kod
      e-postası gitmemeli. Sorun olursa aynı yerden kapat (fonksiyon kalır,
      zararı yok).

## ⏳ 2026-11-13 Play istatistiği haftalık özete (iki adım, sen)

Pazartesi "Mağaza özeti (App Store + Play)" işi Play çökme/ANR oranını ve
kurulum sayısını da basar. Bunun için:

- [ ] **İzin:** Play Console › Kullanıcılar ve izinler › yükleme için
      kullandığın servis hesabı (…@….iam.gserviceaccount.com) › Uygulama
      izinleri: "Uygulama bilgilerini görüntüleme (salt okunur)" ve
      "Toplu raporları indirme" işaretli olsun. Yeni izin birkaç saatte
      işler.
- [ ] **Kova adı:** Play Console › Raporları indir › İstatistikler ›
      "Cloud Storage URI'sini kopyala". `gs://pubsite_prod_…/stats/installs/`
      gibi bir adres gelir; ortadaki `pubsite_prod_…` kısmını GitHub ›
      sandikapp › Settings › Secrets › Actions'a `PLAY_GCS_BUCKET` adıyla ekle.
      Eklemezsen yalnız kurulum satırı atlanır, çökme/ANR yine gelir.
- [ ] Denemek için Actions › "Mağaza özeti" › Run workflow.

## ⏳ 2026-11-12 Ücretsiz alarm tavanı sunucuda (migration 0181)

"Sonsuz alarm" hatası: istemci düzeltmesi tek başına çalışır (deploy
beklemez); 0181 son bekçidir (eski build ya da istemci eksik sayarsa 21.
aktif alarmı reddeder). Yalnız ekleme, eski sürümle uyumlu.

- [ ] PR birleşince Actions › **Supabase deploy** (main, hedef `frankfurt`,
      migrations: true; fonksiyon yok). Sen "Supabase deploy" deyince Claude
      tetikler.
- [ ] Bilinen kenar: tavan yalnız `kapi_acik` açık, aktif cihazı **iOS**,
      Premium'suz hesapta işler. Paywall'ı RC'den kapalı alan **eski iOS
      build'i (≤1.1.6)** kullanan, Premium'suz ve 20+ aktif alarmı olan biri
      21.'yi kuramaz (genel "işlem yapılamadı" görür). Sorun çıkarsa acil
      yol: `premium_ayar.acil_kapali = true` (tüm kilitleri askıya alır) ya da
      tetikleyiciyi kaldıran düzeltme migration'ı.

## ⏳ 2026-11-10 Ocak etkinliği "2027 hedefini koy" (`sandik://hedef`)

Yeni In-App Event taslağı `store_listing/ios/in_app_events/etkinlikler.json`
› `hedef-2027-01`: etkinlik 11–25 Ocak 2027, yayın başlangıcı 4 Ocak,
bağlantı portföy hedefi sayfasını açar. Görsel sahnesi `sahne.html`
(`hedef`, metinsiz, tutar ima etmez); PNG'leri iş akışı kendisi üretir.
Mağazaya hiçbir şey gönderilmedi.

- [ ] Bağlantının çalıştığı build (`sandik://hedef`) mağazada olmalı;
      eski sürümde bağlantı uygulamayı yalnız açar.
- [ ] **4 Ocak'tan önce** (inceleme süresi için en geç 1 Ocak): Actions ›
      "App Store etkinlikleri (taslak)" › `uygula` ✔. Taslak kurulur,
      incelemeye gönderilmez; ASC'de görsel ve metni gör, sonra gönder.

## ⏳ 2026-11-10 ASO: anahtar kelime düzeltmesi, yeni 3. kare, bölgesel fiyat

Dış bir ASO rehberiyle karşılaştırmadan çıkanlar; gerekçe ve ölçüm
`store_listing/ios/ASO_2026_11.md` › "2026-11-10 düzeltmeleri". 1.1.7
yeniden gönderilirken hepsi aynı oturumda girilebilir.

- [ ] **Türkçe anahtar kelime**: eski değer 101 bayttı (sınır 100). Yeni
      değer dosyada (`kâr` → `kar`).
- [ ] **İngilizce (U.S.) anahtar kelime**: yeni değer dosyada (dört tekrar
      çıktı; `halka,arz,gumus,bes,mevduat` girdi).
- [ ] İstersen önce Apple Search Ads › anahtar kelime popülerliğinde
      `halka arz`, `mevduat`, `bes`, `gümüş` bak; 5'in altında çıkanı
      dosyadaki yedeklerle değiştir.
- [ ] **3. ekran görüntüsü** yeniden üretildi ("Trendi tek bakışta gör"):
      `store_listing/final/app_store/iphone_*/03_mum.png` ve
      `final/google_play/telefon_1080x1920/03_mum.png`. Dört boyutta 03'ü
      değiştir.
- [ ] **Bölgesel fiyat**: ASC › Abonelikler › Abonelik fiyatları; Almanya,
      Hollanda, Avusturya, Fransa, Belçika tutarlarına bak (ayrıntı dosyada).

## ⏳ 2026-11-07 Aylık nota kamuya açık haber (0177 + `analiz-hazirla`/`analiz-topla`)

Aylık rapordaki "Önemli gelişmeler" kartları, o ayın kamuya açık haberini
yapay zekânın kendi cümlesiyle (rakamsız) ve kaynak bağlantısıyla gösterir.
Sunucuda Anthropic web araması; varlık başına en çok 2 arama, ayrı batch.
**Varsayılan KAPALI**: secret tanımlanmadıkça aylık not #317 ile birebir aynı.

- [ ] Yayın sırası (Frankfurt, `supabase-deploy.yml` tek dağıtım yeter):
      1) **0177** (yalnız ekler: `varlik_analizi.haberler/haber_red`,
      `analiz_batch.amac/maliyet_usd`), 2) **`analiz-topla`**, 3) **`analiz-hazirla`**.
      ⚠️ Yeni `analiz-hazirla` 0177'siz koşarsa dönem kontrolü (`amac`
      sütunu) hata verir ve aylık not gitmez; migration önce gitmeli.
      Eski istemci yeni sütunu hiç okumaz; uygulama build'i beklemez.
- [ ] Açmak için Supabase › Edge Functions › Secrets: `ANALIZ_HABER_ACIK=1`
      (tam "1"; başka her değer kapalı). Kapatmak: secret'ı sil ya da `0`.
- [ ] Anthropic Console › Settings › Capabilities: web search organizasyonda
      açık olmalı (kapalıysa aramalar hata döner, haber çıkmaz; not etkilenmez).
- [ ] Maliyet: 300 varlıkta ayda ~12–18 $ (arama 6 $ + token). `ANALIZ_AYLIK_TAVAN_USD`
      (varsayılan 50) haber maliyetini de sayar; tahminle aşılacaksa haber
      batch'i gönderilmez, not yine gider.
- [ ] İlk ay kontrolü: `select ticker, haber_red, jsonb_array_length(haberler) from varlik_analizi where tur = 'aylik' order by donem desc limit 50;`
      ve `select id, istek_sayisi, maliyet_usd, durum from analiz_batch where amac = 'haber';`

## ⏳ 2026-11-07 Ortak destek adresi `support@murphysoft.app` (0175)

Uygulama, yasal metinler (Gizlilik/KVKK 1.14, Koşullar 1.12, GDPR 1.7,
Depolama 1.4; yalnız "Sürüm", yeniden onay yok) ve site artık
`support@murphysoft.app` gösteriyor. Mağaza panelleri Claude'un elinde değil:

- [ ] **App Store Connect** › App Information / App Review Information:
      destek (iletişim) e-postasını `support@murphysoft.app` yap.
      Apple ID girişi (`sandikapp.destek@gmail.com`) **değişmez**.
- [ ] **Play Console** › Mağaza ayarları › Mağaza girişi iletişim bilgileri:
      e-posta `support@murphysoft.app`.
- [ ] 0175'i Frankfurt'a yolla (yalnız ekler: üç Türkçe metin satırı).
      Supabase SMTP göndericisi ve `config.toml` aynen kalır.

## ⏳ 2026-11-07 Mevduat vadesi doldu bildirimi (0174 + `calendar-nudge`)

Vade gününün sabahı (09:30 TR) açık mevduatının son dönemi dolan
kullanıcıya tek push. Ekleyerek: yeni defter tablosu, yeni tetikleyici ve
cron işi `calendar-nudge-mevduat-vade`; mevcut anlar değişmez.

- [ ] Yalnız Frankfurt'a, **migration ile fonksiyon AYNI dağıtımda**
      (`supabase-deploy.yml` önce `db push`, sonra fonksiyonları yollar).
      ⚠️ Migration gidip `calendar-nudge` fonksiyonu gitmezse eski fonksiyon
      tanımadığı `deposit_matured` gövdesini TÜFE günü sayar; ayın defteri
      ikinci TÜFE push'unu durdurur ama dağıtımı yarım bırakma.
- [ ] Kontrol: `select jobname, schedule, active from cron.job where jobname = 'calendar-nudge-mevduat-vade';`
      → `30 6 * * *`, `active = true`.
- [ ] İsteğe bağlı kuru deneme: fonksiyona `{"occasion":"deposit_matured","dry_run":true}`
      (x-cron-secret ile) → `would_send` / `users` sayısı döner, push gitmez.

## ✅ 2026-11-06 Tokyo'yu kapatma (duraklat → sil) + Frankfurt yerel yedeği

> **Bitti (2026-11-13):** RevenueCat Frankfurt'ta doğrulandı, ilk yedek 8 Kasım (92 tablo, 0177),
> Tokyo 8 Kasım'da duraklatıldı, 13 Kasım'da silindi; deploy'dan `tokyo` seçeneği ve
> `tool/sema_esitlik.py` kalktı. Kalıcı kural: RC `sunucu` = `frankfurt` kalır.
> Haftalık/günlük yedek senin bilgisayarında zamanlanmış görev (`sandik yedek`).

Neden: Tokyo 18 Ekim'den beri donmuş; verisi bayat, geri dönüş/yedek değeri
yok, Supabase limitlerini yiyor ve hesabını sonradan silenlerin verisi hâlâ
Japonya'da. Bu PR deploy'u yalnız Frankfurt'a çevirdi, günlük "Şema eşitliği"
kontrolünü kaldırdı ve yerel yedek aracını ekledi. Claude Supabase paneline ve
GitHub secret'larına dokunamaz; aşağıdakiler senin.

Sıra (PR birleştikten SONRA; önce duraklatırsan eski deploy varsayılanı kırmızı döner):
1. [ ] **RevenueCat** › Project › Integrations › Webhooks: adres
       `https://ynwymnpdiwudrlxfrmuo.supabase.co/functions/v1/revenuecat-webhook`
       mi? Tokyo adresiyse Frankfurt'a çevir (yoksa satın almalar Premium'u açmaz).
2. [ ] **Tokyo › Authentication › Users**, "Created" sırala: 18 Ekim 21:54 UTC (TR
       19 Ekim 00:54) sonrasında açılmış hesap var mı? Varsa bunlar App
       Store'daki 1.1.6'yı yeni kurup Remote Config gelmeden kaydolanlar;
       Frankfurt'ta hesapları yok. Sayıyı Claude'a söyle (genelde 0).
3. [ ] **İlk yerel yedek** (aşağıdaki "Frankfurt yedeği"), Tokyo'ya dokunmadan önce.
4. [ ] **Tokyo › Project Settings › General › Pause project.** Free planda
       90 gün içinde aynı yerden "Restore" ile geri açılır.
5. [ ] **Remote Config** `sunucu` = `frankfurt` olarak KALIR (App Store'daki
       1.1.6'nın birincil adresi Tokyo; yeni kurulumu RC Frankfurt'a taşıyor).
       `min_build_*` değerlerine dokunma.
6. [ ] **iOS 1.1.7 yayına çıktıktan ve ~30 gün sorunsuz geçtikten sonra**
       (duraklatmadan en geç 90 gün içinde): Tokyo › Settings › **Delete project**.
       Ardından GitHub › Settings › Secrets › Actions: **`SUPABASE_DB_PASSWORD`**
       sil (yalnız Tokyo kullanıyordu). `SUPABASE_ACCESS_TOKEN(_EU)`,
       `SUPABASE_URL(_EU)`, `SUPABASE_ANON_KEY(_EU)` KALIR (hepsi Frankfurt).
       Sonra Claude'a "Tokyo silindi" de: deploy'daki `tokyo` seçeneğini,
       `tool/sema_esitlik.py`'yi ve köprü kodunu temizler.
7. [ ] Bilgi: Google/Apple giriş ayarlarında Tokyo'nun geri dönüş adresi
       (`ybdbzouzhzwthjgwlbmk.supabase.co/auth/v1/callback`) kalabilir, zararsız;
       istersen silme adımında kaldır.

**Frankfurt yedeği (senin bilgisayarında, haftalık).** Frankfurt Free planda,
Supabase otomatik yedek almıyor. Araç salt okur, `~/sandik-yedek/` altına
tablo tablo sıkıştırılmış CSV + özet yazar, en yeni 8 yedeği tutar.
Neden GitHub Actions değil: yedek tüm hesap verisini taşır; GitHub'ın
makinesinde işlenmesi gizlilik metnine yeni bir üçüncü taraf ve herkese
yeniden onay kapısı demek. Otomatik ve metin değiştirmeyen yol Supabase Pro
(25 $/ay, günlük yedek).
- [ ] Bir kez: `python -m pip install "psycopg[binary]>=3.2"` (taşımada kurulmuştu).
- [ ] Panel › Frankfurt › Connect › **Session pooler** adresini al (taşımadaki
      `YENI_DB_URL` ile aynı). Komut İstemi'nde:
      ```
      set YEDEK_DB_URL=postgresql://postgres.ynwymnpdiwudrlxfrmuo@<paneldeki-sunucu>:5432/postgres
      set YEDEK_DB_SIFRE=<veritabanı şifresi>
      cd C:\projects\PortfoyTakip
      python tool\yedek\frankfurt_yedek.py al
      python tool\yedek\frankfurt_yedek.py dogrula %USERPROFILE%\sandik-yedek\<son klasör>
      ```
      Çıktıda "YEDEK TAMAM … N tablo, M satır" görmelisin.
- [ ] Haftalık zamanlama (isteğe bağlı): şifreyi kalıcı ortam değişkenine yaz
      (`setx YEDEK_DB_URL ...`, `setx YEDEK_DB_SIFRE ...`), sonra
      `schtasks /create /tn "sandik yedek" /sc weekly /d SUN /st 03:00 /tr "python C:\projects\PortfoyTakip\tool\yedek\frankfurt_yedek.py al"`.
      Bilgisayar kapalıysa o hafta atlanır.
- [ ] Felaket günü: yeni boş Supabase projesi → `supabase db push` (tüm
      migration'lar) → `set HEDEF_DB_URL=...` → `python tool\yedek\frankfurt_yedek.py geri-yukle <klasör> --onay <yeni ref>`.
      Araç dolu projeye yazmaz; herkes bir kez yeniden giriş yapar. Uygulamayı
      yeni projeye çevirmek ayrıca RC/derleme işi, Claude'a söyle.

## ⏳ 2026-11-02 ASO: mağaza metinleri ve görünürlük (yasin "yapman gerekenleri yap")

Plan: `/mnt/project-files/sandik-aso/ASO_2026_11.md`. Repo tarafı (Play
metinleri, iOS açıklama ilk satırları, girilecek ASC değerleri) bu PR'da;
aşağıdakiler yalnız senin hesabınla yapılabiliyor. Önem sırasıyla:

- [ ] **Play'de herkese açık yayın** (en büyük kaldıraç). Play'de 30 aramanın
      hiçbirinde yokuz; Türkiye'de telefonların çoğu Android. Play metinleri
      `store_listing/tr-TR/` (başlık, kısa açıklama, yenilikler bu PR'da güncel).
- [ ] **1.1.7 App Store gönderiminde** `store_listing/ios/ASO_2026_11.md`
      tablosundaki ad, alt başlık, anahtar kelime (TR + İngilizce) ve "Bu
      sürümde yeni" metnini gir. Açıklama: `store_listing/ios/tr/description.txt`.
- [ ] **Apple Search Ads marka kampanyası**: "sandık" (ı ile) aramasında
      hiç çıkmıyoruz, metinle çözülmüyor. Exact match `sandık`, `sandık
      uygulama`, `sandık portföy`; günlük tavan 50–100 ₺, 2 hafta sonra
      kurulum başına maliyete bak.
  - 2026-11-23: hesap açma adımları (Advanced, Türkiye, kart, App Store
    Connect bağlantısı, iletişim support@murphysoft.app) ve ölçüm kararı
    Claude Doc "Sandık için Apple Ads: hesap açma ve ilk kampanya"
    (https://claude.ai/artifact/M1Ta47XhekjjarNQrVBhrc). Kelime ve bütçe
    listesi `store_listing/reklam/KAMPANYA_KURULUMU_2026_11.md`.
    Sıra: hesabı aç → A/B/C kampanyalarını duraklatılmış kur → önce A'yı
    aç, 3–5 gün sonra B ve C. Para birimi seçimi sonradan değişmez; TRY
    varsa onu seç. Kod değişikliği yok (1. faz yalnız yükleme ölçer).
- [ ] **Aboneliği öne çıkar** (App Store Promotion) ve **3 özel ürün
      sayfası** (altın, temettü, enflasyon): değerler aynı dosyada.
- [ ] Mağazadaki her yoruma cevap ver (puan sayısı 11; rakip 203).

## ⏳ 2026-11-05 Aralık "Enflasyon günü" görseli Ekim TÜFE'siyle yenilendi

Görsel kaynağı (`store_listing/in_app_events_uretici/sahne.html`, `AYLIK`)
artık Kasım 2025 – Ekim 2026 (TÜİK Ekim: aylık %2,58, yıllık %29,77). ASC'deki
Aralık taslağı hâlâ Eylül verisiyle çizilmiş eski görseli taşıyor; onarıcı koşu
tamamlanmış görsele dokunmadığı için yeni `gorsel_yenile` girdisi eklendi.
Mağazaya hiçbir şey gönderilmedi.

- [ ] **19 Kasım'dan önce** (yayın başlangıcı): Actions › "App Store
      etkinlikleri (taslak)" › `uygula` ✔ + `gorsel_yenile` =
      `enflasyon-gunu-2026-12`. Yalnız Aralık taslağının iki görseli silinip
      yenisi yüklenir; incelemeye gönderilmez. İstersen Claude'a "Aralık
      görselini yükle" de, o koşturur.
- [ ] Taslak zaten incelemeye gönderildiyse Apple görseli değiştirmeye izin
      vermez: ASC'de taslağı geri çek ya da görseli elle değiştir
      (PNG'ler: iş özetinin artifact'i veya `node cek.mjs`).

## ⏳ 2026-10-31 (onay senin) App Store tanıtım metni her ayın 3'ünde TÜFE ile

Müşteri raporu 30 Eki #3 (yasin "yap"). İş `asc-tanitim-tufe.yml` her ayın
3-5'inde koşar, metni iş özetine yazar. Kalıp
`store_listing/ios/tr/tanitim_tufe.json`; `onay: false` iken mağazaya
**yazmaz**.

- [ ] 3 Kasım'daki ilk koşunun metnini oku (Actions › "App Store tanıtım
      metni (TÜFE)" › özet); yıllık oranı TÜİK'in açıkladığıyla karşılaştır.
- [ ] Uygunsa Claude'a "tanıtım metnini aç" de: `onay` true yapılır, iş
      elle bir kez "uygula" ile koşulur, sonraki aylar kendiliğinden yazar.

## ⏳ 2026-10-27 (karar senin) Avrupa'daki Türkler: sandık AB mağazalarında görünsün

Ar-Ge 27 Eki #3, yasin: "yapılacaklara ekle". Apple, AB DSA "trader"
beyanı olmayan uygulamayı AB ülkelerinin App Store'unda göstermiyor;
beyan 2026-10-01'den beri bekliyor (aşağıdaki 2026-10-01 notu). Almanya,
Hollanda, Avusturya, Fransa ve Belçika'da Türkiye'de altın/fon tutan büyük
bir kitle var; uygulama hazır (euro baz para birimi, sunucu Frankfurt'ta).
Kod değişikliği yok, uygulama ülkeye göre dallanmaz.

- [ ] App Store Connect › Uygulama › **Fiyatlandırma ve Bulunabilirlik**:
      AB ülkeleri açık mı bak.
- [ ] Business › **Dijital Hizmetler Yasası**: tacir beyanını doldur.
      ⚠️ Bireysel geliştiricide adres, telefon ve e-posta AB mağaza
      sayfasında herkese görünür; görünmesini istemediğin bilgi için önce
      şirket/iş adresi seçeneğine bak. Bu kişisel bir karar.
- [ ] Beyan onaylanınca DE, NL, AT, FR, BE'yi bulunabilirliğe ekle.
- [ ] AB vitrininde sayfanın hangi dilde göründüğüne bak (Türkçe metin
      görünmüyorsa İngilizce metin zaten hazır). Sonucu thread'e yaz;
      gerekirse GDPR cümlelerine bakılır.

## ⏳ 2026-10-26 (isteğe bağlı) Fiyat alarmı Odak modunu da delsin

Alarm bildirimi artık acil öncelikle gidiyor; Odak modu açıkken de
görünmesi için iOS "Zaman Duyarlı Bildirimler" yeteneği gerekir. Kod
eklenmedi: yetenek uygulama kimliğinde açılmadan eklenirse TestFlight
imzası kırılır.

- [ ] developer.apple.com › Identifiers › `com.sandik.app` › **Time Sensitive
      Notifications** işaretle → Save. Profiller CI'da yeniden üretilir.
- [ ] Bunu yaptığını thread'e yaz; yetki satırı ve `time-sensitive` önemi
      küçük bir PR'la gelir.

## ⏳ 2026-10-26 Google Search Console: web sitesini kaydet (3 Kasım TÜFE gününden ÖNCE)

Site haritası (`docs/sitemap.xml`) ve paylaşım görselleri hazır. 3 Kasım'da TÜFE
açıklanınca enflasyon sayfası aranacak; Google'ın sayfayı o güne kadar tanıması için:

- [ ] search.google.com/search-console → **Mülk ekle** → **URL ön eki** (alan adı
      değil): `https://yasincirali.github.io/sandikapp/`
- [ ] Doğrulama yöntemi **HTML dosyası**: Google'ın verdiği `googleXXXX.html`
      dosyasını indir, thread'e ver. Claude onu `docs/`'a ekler (PR + birleşme),
      sayfa yayınlanınca Console'da **Doğrula**.
- [ ] Doğrulandıktan sonra Console › **Site haritaları** → `sitemap.xml` yaz → Gönder.
- [ ] (İsteğe bağlı) URL denetimi → `https://yasincirali.github.io/sandikapp/enflasyon/`
      → **Dizine eklenmesini iste**.

Not: `robots.txt` bu repodan yazılamaz. Google onu alan kökünde
(`yasincirali.github.io/robots.txt`) arar; o dosya `yasincirali.github.io`
reposuna aittir. Gerek de yok: robots.txt olmayınca her şey taranabilir sayılır;
site haritası Console'dan gönderilir. `docs/indir/` `noindex` taşıdığı için
haritada yok (yönlendirme kapısı, arama sonucunda yeri yok).

## ⏳ 2026-10-24 Mağaza metni: yatay tam ekran grafik ve çizim (1.1.7 gönderiminde)

> **2026-10-25 güncellemesi:** aynı dosyalara tek varlık widget'ı (ana ekran +
> kilit ekranı, iOS) ve aramada hızlı hesap ("5 çeyrek kaç TL?") satırları
> eklendi; tanıtım metni widget'ı öne alıyor. Karakterler: ASC açıklama
> 3.140 / 3.308, Play 2.744 / 2.661, tanıtım 152 / 161. Aşağıdaki sayılar
> 24 Ekim'indir; yapıştırma adımları aynı.
>
> **2026-10-25 akşam (sadeleştirme):** ASC açıklaması 45 maddeden 5 başlık
> altında 20 maddeye indi; ilk iki satır altın/döviz sahibine konuşuyor
> (kuyumcu alış-satış farkı, enflasyon, gerçek kâr). Yeni satırlar
> "Bozdurursan / Alırsan" iki fiyat ve "Çizdiğin grafiği paylaş"; Play
> metni kelimeleri koruyup yalnız bu iki satırı aldı. 1.1.7 gönderiminde
> **dört dosyanın güncel hâlini** yapıştır (eski metni değil). Karakter:
> ASC 2.375 / 2.322, Play 3.248 / 2.864 (sınır 4.000).
>
> **2026-10-30 (Ar-Ge 08:45 #2, "1,2,3 yap"):** 29 Ekim alarm paketi ve
> Vitrin widget'ı eklendi. ASC açıklamasında BİLDİRİM bölümüne üç alarm
> satırı (her geçişte, günlük yüzde, grafikte çizgi) ve Vitrin satırı; tanıtım
> metni alarm ve Vitrin'i öne alıyor; Play "Yenilikler"de "tek dokunuşla
> yeniden kur" satırı alarm satırına dönüştü. Karakter: ASC 2.363 / 2.506,
> tanıtım 152 / 161 (sınır 170), Play notu 465 / 497 (sınır 500).
> Uygulamadaki 1.1.7 notu da aynı (`surum_notlari.dart`, 8 madde).

Metin repoda hazır; mağazadaki build'de olmayanı vaat etmemek için
**yalnız özelliği taşıyan sürüm (1.1.7 ya da sonrası) gönderilirken**
yapıştırılır (App Store 2.3.1(a), "mağaza incelemesi = mağaza kullanıcısı").

- [ ] **ASC açıklama** (1.1.7 "Prepare for Submission" sayfasında):
      Türkçe alana `store_listing/ios/tr/description.txt`, İngilizce (U.S.)
      alana `store_listing/ios/en/description.txt` (yeni bölüm "YATAY TAM
      EKRAN GRAFİK VE ÇİZİM"; 2.996 / 3.145 karakter, sınır 4.000).
- [ ] **Play tam açıklama** (Android yayına çıktığında / 1.1.7 ile):
      `store_listing/tr-TR/full_description.txt` ve `en-US/` (2.692 / 2.589).
- [ ] **Tanıtım metni** (sürümsüz, anında değişir): 1.1.7 mağazada
      **yayına çıktıktan sonra** `store_listing/ios/tr/promotional_text.txt`
      (140/170) ve `ios/en/` (139/170). Önce yapıştırırsan eski sürümdeki
      kullanıcı olmayan özelliği okur.
- [ ] **Anahtar kelime önerisi** (yeni sürümle yayınlanır, 100 sınırı;
      ASC sayacına bak, Türkçe harfleri bayt sayabilir):
      - Türkçe: `sandik,borsa,bist,yatırım,döviz,dolar,kur,tefas,kâr,zarar,tüfe,reel,getiri,teknik,analiz,çizim`
        (94; `birikim`, `varlık`, `gümüş` çıktı. Sayaç izin verirse sona `,trend`).
        `teknik` + `analiz` ayrı: Apple birleştirir ("teknik analiz").
      - İngilizce (U.S.): `portfoy,hisse takip,fon takip,kar zarar,reel getiri,tufe,gram altin,yatirim,teknik analiz,cizim`
        (95; `borsa` Türkçe alanda var, `ons` ve `net worth` çıktı).
      - Kelimeler `ASO_2026_09.md` kümesinin üstüne kuruldu; iki hafta sonra
        `aso_siralama.py` ile "teknik analiz", "grafik çizim" sırasına bak.
- [ ] **Görsel:** `store_listing/SCREENSHOT_PLAN.md` §7 (yatay grafik + iki
      çizim, demo hesabı). Gerçek cihazda yan çevirip çek, galerinin sonuna koy.

## ⏳ 2026-10-24 Altın, döviz ve kripto alarmları 5 dakikada (0168)

İstemci değişmez; eski sürümler etkilenmez. Yeni cron işi
`check-price-alerts-hizli` eski 30 dakikalık işin açık/kapalı durumunu alır
(Frankfurt'ta kapalı, Tokyo'da açık doğar).

- [ ] Sıra: önce `check-price-alerts` fonksiyonu (iki sunucu), sonra 0168
      migration'ı. Ters sıra kırıcı değil: eski fonksiyon `turler`'i bilmez ve
      5 dakikada bir HER alarmı değerlendirir (BIST/fon için gereksiz Yahoo/TEFAS
      isteği), ama tek atış damgası tekrar bildirimi önler.
- [ ] Bir gün sonra: `select jobname, status, count(*) from cron.job_run_details d
      join cron.job j using (jobid) where j.jobname like 'check-price-alerts%'
      and start_time > now() - interval '1 day' group by 1, 2;` → hızlı iş
      ~140 satır, hepsi `succeeded`.

## ⏳ 2026-10-23 Yumuşak güncelleme kartı (Remote Config)

Yeni build'de ana sayfada kapatılabilir "Yeni sürüm hazır" kartı var. Hiçbir
şeyi kilitlemez; zorunlu kapı (`min_build_*`) ayrı kalır. Anahtar tanımsızken
kart görünmez, yani bugün hiçbir şey değişmez.

- [ ] Console'da iki **sayı** anahtarı oluştur, varsayılan `0`:
      `onerilen_build_ios`, `onerilen_build_android`.
- [ ] Bir düzeltme mağazada **yayına çıktıktan sonra** (incelemede değil)
      o build'in numarasını yaz ve Publish. iOS'ta build numarası
      (ör. 1785274515), Android'de versionCode (ör. 248). İncelemedeki
      build'i yazarsan kullanıcı mağazada güncelleme bulamaz.
- Kartı kapatan kullanıcı aynı numarayı bir daha görmez; daha yeni bir
  numara yazınca yeniden görür.

## ⏳ 2026-10-22 Veritabanı: bir kez yer geri alma (isteğe bağlı)

0167 Zirve varlık ölçümlerini 7 güne indirdi (okuyan her yer zaten son 24
saate bakıyordu); tablo bundan sonra büyümez. Silinen ve şişmiş satırların
yeri Postgres'in içinde kalır, diske dönmez. Diske geri vermek için Frankfurt
SQL Editor'da **her satırı ayrı çalıştır** (birlikte çalışırsa 25001 hatası):

- [ ] `vacuum full public.user_roi_snapshots;` (870 satır için 3,4 MB)
- [ ] `vacuum full cron.job_run_details;` (9 satır için 3,1 MB)
- [ ] `vacuum full public.zirve_allocation_snapshots;`

Her biri saniyenin altında biter; veri değişmez. Sonra Actions ›
"Veritabanı boyutu" çalıştırıp yeni boyuta bak.

## ⏳ 2026-10-20 Bayrak emekliliği, 1. parti (yalnız kod)

Mağazada uzun süredir açık beş bayrak koddan kalktı; özellik artık koşulsuz:
`donem_hafizasi`, `portfoy_dagilim_cubugu`, `genel_arama`,
`tur_secici_izgara`, `mevduat_banka_secici`. Yeni build'de davranış
değişmez (zaten açıktı).

- [ ] Console'da bu beş anahtarı **silme ve `true` bırak**: telefonlardaki
      eski build'ler hâlâ okuyor; silinirse kod varsayılanı `false`'a düşer
      ve eski sürümde özellik kapanır. Eski sürümler kullanımdan düşünce
      (Analytics'te sürüm dağılımına bak) silinebilir.

## ⏳ 2026-10-19 Zirve varlık oranları + Premium kapısı (0158, yasal metin 1.13)

Zirvedeki portföyler varlık bazında (sembol + oran) görünür; içeride olanlar
(`ilk_uye`) tam görür, yeni katılım ve ayrıntı Premium. Sunucu değişikliği
ekleyerek: eski build eski RPC'yi okur, değişmez.

Yayın sırası (birleştirmeden sonra, iki sunucu; Frankfurt canlı):
1. [ ] Supabase deploy: migration **0158** (Frankfurt → Tokyo). `ilk_uye`
       bayrağı o an rızası etkin olan herkese yazılır; geç kalınırsa arada
       katılan da "ilk üye" sayılır (zararsız, yalnız cömert).
   Aynı deploy'da **0162** (`assets.maliyet_bilinmiyor`, boş geçilebilir
       kolon; yoksa uygulama sütunsuz yeniden dener, eski build görmez).
2. [ ] Ardından `leaderboard-snapshot` fonksiyonu (iki sunucu). Önce fonksiyon
       giderse yeni kolon olmadığı için yazma kırılır; sıra önemli.
3. [ ] Yasal metin 1.13 (Gizlilik/KVKK), Koşullar 1.11, Açık Rıza 1.6, Zirve
       rızası 2026-10-20: "Onay sürümü" artmadı, genel yeniden onay kapısı
       açılmaz. Zirve katılımcısı listede yeni Zirve metnini bir kez onaylar;
       onaylamayanın sembolleri başkasına görünmez.
4. [ ] Karar bekliyor: Zirve rızasındaki sembol paylaşımı için avukat
       görüşü istenecek mi (açık "Zirve rızası avukat" kararı).

## ⏳ 2026-10-20 İyileştirme raporu: sunucu tarafı (0159 + iki fonksiyon)

Rapor: https://claude.ai/artifact/UpzWDoUeGUn8yBozCCVde6

- [ ] PR birleşince Actions › **Supabase deploy** (main, hedef `ikisi`,
      migrations: true, functions: `portfoy-yorumla,ekstre-esle`). Sıra önemli
      değil ama migration önce gider: iki fonksiyon 0159'un `ai_hiz_kapisi` ve
      `ekstre_sablon_hata_bildir` RPC'lerini çağırır; RPC yoksa AI isteği 503
      döner (para harcanmaz, kullanıcı "şu an olmadı" görür).
- [ ] Deploy'dan sonra her iki projede bir kez (SQL Editor, tek ifade):
      `vacuum full public.snapshots;` — 0159 35 günden eski anlık görüntüleri
      günde bir noktaya indirir; silinen yer diske ancak vacuum'la döner.
- [ ] Bilgi: `supabase-deploy.yml`'in `sql` girdisi artık gerçekten salt okunur
      (`read_only`), tek ifade kabul eder ve e-posta/telefon gibi kişisel veri
      kolonu adı geçen sorguyu çalıştırmaz (log herkese açık).
- Eski sürümler etkilenmez: `db_logs` tavanı hata fırlatmaz, sessizce atlar;
  anlık görüntü okuyan yüzeyler pencerenin ilk/son değerini kullanır.

## ⏳ 2026-10-17 Dönem özeti anahtarı (bayraksız) + takip listesinde fon hareketi

- [x] Remote Config'te bir şey yapma: anahtar bayraksız geldi (yasin
      2026-10-17, "her özelliği kapatma"). Ayarlar › Bildirimler'de brifing
      saatinin altında "Dönem özeti bildirimleri"; kapatınca haftalık + aylık
      özet push'u gelmez. RC'de `ozet_bildirimi_anahtari` oluşturduysan silebilirsin.
- [ ] Takip listesi fon hareketi bayraksız: `check-price-alerts` fonksiyonu
      iki sunucuya dağıtılır (Claude, birleştirmeden sonra Supabase deploy). Fon izleyen
      kullanıcı fon günde ≥%2 oynadığında hafta içi 18:25 TR'de mevcut
      "Takip listende" push'unu alır; hisse eşiği %5 aynı.

## ⏳ 2026-10-14 App Store 2.3.1(a): test kitlesi kurulum kanalıyla değil hesapla

Apple "inceleme ortamını tespit edip Remote Config ile farklı davranma"yı
gizli özellik sayıp reddediyor. #173'ten beri uygulama `dagitim` sinyaliyle
TestFlight'ı ayırıyordu; inceleme cihazı da TestFlight gibi göründüğü için
inceleyen kişi "TestFlight 1.1.6" değerlerini (paywall, Frankfurt) görürdü.
Yeni build `dagitim` göndermez; oturumdaki hesabın UUID'sini `hesap`
sinyali olarak gönderir. Yasal metin değişmez: hesap kimliği Firebase'e
(Analytics) zaten gidiyor, Açık Rıza Metni "uzaktan ayar"ı sayıyor.

Sıra (yeni build TestFlight'a çıkınca, mağazaya göndermeden ÖNCE):
1. [ ] Testçi hesap UUID'lerini topla (Supabase › Authentication › Users,
       e-postayla ara; salt okunur). Tokyo ve Frankfurt'ta UUID aynı.
       **App Review demo hesabını listeye KOYMA.**
2. [ ] Firebase › Remote Config › Conditions › **Yeni koşul "Test kitlesi"**:
       Custom signal › anahtar `hesap` › *exactly matches* › UUID'ler
       (küçük harf). Save.
3. [ ] "TestFlight 1.1.6" koşulunda değeri olan HER parametreye aynı değeri
       "Test kitlesi" koşulu için de gir (`sunucu`=frankfurt,
       `premium_hediye_kesim`, `paywall_enabled`, test bayrakları…).
       Koşul sırasında "Test kitlesi" üstte olsun. **Publish changes.**
4. [ ] Yeni build'le TestFlight'ta giriş yap: birkaç saniye içinde
       "yeniden başlat" (Frankfurt) gelmeli, test bayrakları açık olmalı.
       Çıkış yapınca bir sonraki fetch'te mağaza değerlerine döner.
5. [ ] Testçiler yeni build'e geçince "TestFlight 1.1.6" koşulunu ve ona
       bağlı değerleri SİL (eski build'ler hâlâ `dagitim` gönderir;
       silinince onlar mağaza değerlerini alır). Mağaza gönderiminden önce.
6. [ ] Android testçileri de aynı listeye eklenebilir; ayrı "Android test"
       koşulu artık gerekmez.

## ⏳ 2026-10-13 Ekran görüntüsünden maliyet (bayrak `ekran_goruntusu_maliyet`, Premium)

İçe aktarma ekranında "Ekran görüntüsünden ekle" (ekstre okunduysa "Maliyetleri
ekran görüntüsünden doldur"): banka/aracı kurum uygulamasının portföy ekranından
adet ve ortalama maliyet telefonda okunur (iOS Vision, Android ML Kit). Sunucu,
migration ve yasal metin değişikliği YOK; görüntü telefondan çıkmaz.
Ayrıntı: `docs/EKSTRE_MOTORU.md` "Ekran görüntüsünden maliyet".

- [ ] TestFlight'ta dene: Remote Config `ekran_goruntusu_maliyet` (Boolean,
      varsayılan `false`) → "TestFlight 1.1.6" koşulunda `true` → Publish.
      Koşulun custom signal değeri `kapali` duruyorsa önce `testflight` yap.
      Varsayılanı değiştirme.
- [ ] Kendi banka/aracı kurum uygulamalarından birkaç ekran görüntüsüyle dene;
      okunmayan bir düzen olursa görüntünün maskeli hâlini (ad/hesap no
      kapalı) thread'e at, kuralı ona göre genişletirim.
- [ ] Bilinen sınır: Android'de bankaların çoğu uygulamasında ekran görüntüsü
      engelli (FLAG_SECURE); orada iPhone ya da aracı kurumun web ekranı gerekir.
- [ ] İlk Android kurulumunda ML Kit modeli Play hizmetlerinden iner; inmeden
      denenirse "Görüntü okunamadı" çıkar, biraz sonra yeniden dene.

## ⏳ 2026-10-13 SANDIK X (Twitter) hesabı — günlük taslak + Telegram onayı (0146)

Kod dalda, **her şey kapalı**: `x-paylas` `X_BOT_MODU` secret'ı olmadan 503 döner,
uygulama hiçbir şey görmez, kullanıcı verisi kullanılmaz (yasal metin değişmez).
Fizibilite + içerik kuralları: proje klasörü `twitter-bot/fizibilite.md`.
Önizleme: https://claude.ai/artifact/GPwtuCmf67XGZnAA97G63J

Akış: hafta içi TR 19:40 taslak (Cuma haftanın özeti, TÜİK günü TÜFE) → Telegram'da
sana kart + metin + **Yayınla / Reddet** → onay X'e gider. 36 saatte onaylanmayan bayatlar.

- [x] Birleşince Supabase deploy (hedef `ikisi`, `include_all=true` çünkü 0147/0148 önce girdi; migration 0146 + `x-paylas`, `x-onay`) — Claude yapar.
- [ ] **Telegram (onay kanalı, 2 dk):** @BotFather → `/newbot` → token. Bota bir kez
      `/start` yaz (bot sana ilk mesajı ancak böyle atabilir). Kendi sohbet kimliğin:
      @userinfobot.
- [ ] Supabase › Edge Functions › Secrets — **yalnız canlı proje (Tokyo)**; iki projede
      birden açılırsa iki sunucu aynı Telegram botunun webhook'unu birbirinden kapar.
      Frankfurt'a taşınırken secret'lar taşınır, webhook ilk turda kendini kaydeder.
      `X_BOT_MODU=taslak`, `TELEGRAM_BOT_TOKEN`, `TELEGRAM_ADMIN_CHAT_ID`,
      `TELEGRAM_WEBHOOK_SECRET` (32+ karakter, yalnız harf/rakam/`_`/`-`).
      Bu aşamada onay **X'e göndermez**; 1–2 hafta taslakları beğen/reddet.
- [ ] **X hesabı:** "sandık" hesabını aç; profil + kapak görseli `twitter-bot/gorseller/`.
      Bio: "Piyasanın günlük özeti: fon akışı, enflasyon. Sayılarla, sade. Kaynaklar:
      TEFAS, TÜİK. Yatırım tavsiyesi değildir." Ayarlar › Hesabın › Otomasyon'dan
      **"Otomatik hesap" etiketini** kendi kişisel hesabına bağla (X kuralı).
- [ ] **X Developer** (developer.x.com, bot hesabıyla giriş): uygulama oluştur, kullandıkça
      öde kredisi yükle (10 $ ≈ 600 gönderi). User authentication › **Read and write**,
      OAuth 1.0a. Keys and tokens: API Key/Secret + Access Token/Secret (bot hesabının).
- [ ] Secrets (Tokyo): `X_API_KEY`, `X_API_SECRET`, `X_ACCESS_TOKEN`, `X_ACCESS_SECRET`,
      sonra `X_BOT_MODU=yayin`. Bundan sonra "Yayınla" X'e atar.
- [ ] İsteğe bağlı (2026-10-15): `X_BOT_MODU=otomatik` → taslak onaysız X'e gider, Telegram'a
      yalnız "Otomatik yayınlandı: link" gelir. Geri dönüş: `yayin` (onaylı).
- [ ] Sabah gönderisi (0153, 2026-10-15): hafta içi 09:30, Pazartesi haftanın takvimi, diğer
      günler dünün fon getirileri. Ayar gerekmez; akşamla aynı `X_BOT_MODU`'yu kullanır.
      Takvim yalnız `x_takvim` tablosundaki doğrulanmış olaylardan yazılır (Ekim–Aralık 2026:
      TCMB ve Fed kararları, Enflasyon Raporu). TÜİK/BLS TÜFE günleri ve 2027 takvimi
      eklenmedi: resmi takvimden doğrulanınca yeni migration ile eklenir (iki sunucu).
      Olay olmayan Pazartesi fon getirisi atılır.
- [ ] Petrol (0157, 2026-10-19): Cuma özetine Brent satırı için ücretsiz EIA anahtarı al
      (https://www.eia.gov/opendata/register.php) ve **iki sunucuya** `EIA_API_KEY` olarak gir.
      Anahtar yokken satır atlanır. ABD işsizlik/istihdam ve etiketler ayar istemez.
- [ ] Altın/dolar (karar): `X_KUR_IZINLI=1` açılırsa Salı–Cuma sabah kartı "dünün piyasası"
      olur (gram altın, dolar, euro + fon kategorileri) ve Cuma özetine kur satırları girer.
      Veri truncgil'den; kamuya yeniden yayın hakkı belirsiz, karar senin.
- [ ] İsteğe bağlı: `X_KUR_IZINLI=1` (haftalık karta gram altın/dolar/euro — truncgil
      verisinin kamuya yayın hakkı belirsiz, kararı senin); `X_BOT_AI=0` (model yerine
      şablon metin; maliyet sıfır).
- [ ] Karar (önerilir): sermaye piyasası avukatına tek seferlik "olanı anlatan, yönlendirmeyen
      otomatik veri hesabı" görüşü.

## ⏳ 2026-10-13 Ekstre metin yolu + banka şablonu hafızası (0147, bayrak `ekstre_metin_yolu`, Premium)

"Yapay zekâyla eşle" kelimeleri açık metni yollar (rakamlar yine gizli), önce Haiku 5.5;
okunan banka düzeni şablon olarak saklanır, aynı düzen bir daha modele gitmez.
Kapalıyken istek birebir eski (anonim iskelet, Sonnet). Ayrıntı: `docs/EKSTRE_MOTORU.md`.

- [ ] Birleşince Supabase deploy (hedef `ikisi`, migrations + fonksiyon `ekstre-esle`).
- [x] **Yasal metin (2026-10-14, 0149):** Gizlilik 1.11 §5.4 + KVKK 1.11 §5.2 metin yolunu
      ve banka şablonunu anlatır; yalnız "Sürüm" arttı, kimseye onay ekranı çıkmaz.
      `ekstreAiRizaSurumu` = `2026-10-14`. Açık Rıza Metni'ne bölüm EKLENMEDİ: o belgede
      "Onay sürümü" satırı yok, her sürüm artışı herkese rızayı yeniden okuturdu; rıza
      zaten ilk kullanımda kartla alınıyor.
- [ ] Önce yalnız kendi cihazında dene: Remote Config `ekstre_metin_yolu` (Boolean,
      varsayılan `false`) → kendi test koşulunda `true`. Varsayılanı değiştirme.
- [ ] Bakım: Supabase SQL (salt okunur) `select model, count(*), sum(maliyet_usd) from
      ekstre_esleme_kaydi group by 1;` — `sablon` satırları modelsiz okunan dosyalardır.

## ⏳ 2026-10-13 AI portföy yorumu — Özet'te geçen hafta / geçen ay (0145, Premium; bayrak 2026-11-02'de kalktı)

Kod ve şema main'de. Uygulama tarafı 2026-11-02'den beri açık (Premium görür, ücretsiz
kilitli görür); fonksiyon `PORTFOY_YORUM_ACIK` secret'ı olmadan 503 döner, kart "şu an
kullanılamıyor" der. Yeniden onay kapısı açılmaz (rıza ilk kullanımda). Tasarım: https://claude.ai/artifact/DMeJXyFCGt2Ff4vjUgRb6z

- [ ] Birleşince Supabase deploy (hedef `ikisi`, migrations + fonksiyon `portfoy-yorumla`).
- [x] **Yasal metin (2026-10-14, 0149):** Gizlilik 1.11 §5.5 (+ §3.2, §4, §5, §6, §7, §12),
      KVKK 1.11 §5.2, Koşullar 1.9 (yatırım tavsiyesi değildir). Rıza ilk kullanımda kartla
      alındığı için (13 Ekim istisnası) yalnız "Sürüm" arttı, "Onay sürümü" ve Açık Rıza
      Metni aynı; kimseye yeniden onay ekranı çıkmaz. `portfoyYorumRizaSurumu` = `2026-10-14`.
      Migration 0149 iki sunucuya gidince tamam.
- [x] **30 örnek karşılaştırması → gerçek kullanımdan ölçüm (2026-10-14).** Ayrı test
      koşulmuyor, GitHub'a anahtar eklenmiyor. TestFlight'ta birkaç hafta sonra Haiku'nun red
      oranı `portfoy_yorumlari`'ndan (salt okunur SQL) ölçülür; %10'u geçerse haftalık
      Sonnet'e geçer (`_shared/portfoy_yorum.ts` › `MODEL`).
- [ ] **Seçili dönem + varlık detayı + ekonomist üslubu (2026-10-14, 0151 + 0152).** Kartın ilk
      sekmesi Performans'ın seçili dönemi (1H…5Y), varlık detayında da aynı kart; yorum
      enflasyon, dolar, altın, BIST 100 kıyası ve oynaklıkla yazılır (Sonnet 5.5). Yorum gün
      başına saklanır, 7 gün tutulur. Günlük hak varsayılanı 3 → 10. Yasal metin Gizlilik/KVKK
      1.12, Koşullar 1.10 (yalnız "Sürüm"). **Sıra:** birleşince Supabase deploy (hedef
      `ikisi`, migrations **ve** fonksiyon `portfoy-yorumla` birlikte; önce 0151 sonra
      fonksiyon). Fonksiyon 0151'siz giderse yeni kolonlara yazamaz; eski build'ler etkilenmez.
- [x] Supabase › Edge Functions › Secrets: `PORTFOY_YORUM_ACIK=1` (yasin 12 Kas; paywall ön kontrolü 12 Kas 15:13 doğruladı).
      İsteğe bağlı: `PORTFOY_YORUM_GUNLUK` (varsayılan 10; 0151'e kadar 3), `PORTFOY_YORUM_AYLIK`
      (kişi başı takvim ayında yeni yorum, varsayılan 30; yasin 2026-11-02), `PORTFOY_YORUM_AYLIK_TAVAN_USD`
      (varsayılan 100; aşılınca Haiku'ya iner, 3 katında o ay durur). Aylık sınır fonksiyonla
      gelir: birleşince Supabase deploy (functions açık) yoksa eski fonksiyon yalnız günlük sınırı uygular.
- [x] ~~Firebase Remote Config: `portfoy_ai_yorumu`~~ **Bayrak kalktı (2026-11-02,
      yasin: "kitleden bağımsız… tüm free ve premium kişilerde olması gerektiği gibi
      durmalı").** Kart paywall'un diğer özellikleri gibi kodla gelir: Premium görür,
      ücretsiz hesap kilitli görüp paywall'a gider. Console'daki anahtar artık okunmaz,
      silinebilir. Sunucu kapısı durur: yukarıdaki `PORTFOY_YORUM_ACIK=1` secret'ı
      girilmeden Premium kullanıcı "Yapay zekâ yorumu şu an kullanılamıyor" görür —
      secret, paywall ön kontrolünde (`tool/paywall_on_kontrol.py`) zorunlu listede.

## ⏳ 2026-10-12 Zirve: "Neden henüz havuzda değilsin?" kartı (0144)

Yalnız ekleme; eski uygulama sürümleri etkilenmez, sıra serbest.
- [ ] Birleşince Supabase deploy (hedef `ikisi`, migrations açık) → **0144** iki sunucuya.
  Fonksiyon dağıtımı gerekmez. 0144 gitmeden yeni build kartı göstermez (eski ekran kalır).

## ⏳ 2026-10-12 Perplexity MCP (bulut oturumları)

Kurulum betiği hazır; çalışması için Project settings › Cloud environment › ortamın dişlisi:
- [ ] **Ortam değişkeni** `PERPLEXITY_API_KEY` = Perplexity API anahtarın (perplexity.ai › API). Sohbete yapıştırma.
- [ ] **Ağ erişimi:** Allowed domains'e `api.perplexity.ai` ekle (ya da daha geniş erişim seviyesi).
- [ ] Sonra açılan yeni thread'de `perplexity` sunucusu ve 4 aracı (`perplexity_ask/_search/_reason/_research`) görünür.

## ⏳ 2026-10-11 Mağazaya 1.1.6: paywall KAPALI çıkış → sonra açılış → Frankfurt

Senin kararın (11 Ekim): GİB 20/B yazısı ve banka hesabı bitene kadar
Premium ve paywall mağazada **kapalı**; ücretsiz yenilikler açık. Kod
değişikliği yok, hepsi Remote Config. TestFlight'ta mağaza görünümünü
denedin (koşul `kapali`, admin olmayan hesap): "bu versiyonla ok".

**A. 1.1.6'yı mağazaya göndermeden önce**

- [ ] **Denemeyi geri al:** Conditions › "TestFlight 1.1.6" › Custom signal
      değeri `kapali` → `testflight` › Save › **Publish changes**. Unutulursa
      testçiler de mağaza değerlerini alır (zararsız ama TestFlight'ta
      kilitleri artık denemezsin).
- [ ] **Varsayılan (koşulsuz) değerler**, Parameters › Default value:
      · `paywall_enabled` = false · `premium_hediye_kesim` = boş
      · `raporlar_kapisi`, `fon_xray_kalem`, `paywall_deste`,
        `ekstre_ai_esleme`, `varlik_hero_gecisi` = false
      · `paywall_watchlist_limit` = **5** (konsolda 10 duruyordu; paywall
        kapalıyken okunmaz ama açılışta ücretsize 10 verir)
- [ ] **Mağazada görünecek ücretsiz bayraklar** varsayılanı true:
      `coklu_hesap`, `coklu_portfoy`, `abd_hisse`, `eurobond`,
      `varlik_masraflari`, `goz_alici`, `birikim_serisi`, `tur_secici_izgara`,
      `mevduat_banka_secici`, `genel_arama`, `performans_tek_akis`,
      `portfoy_dagilim_cubugu`, `varlik_detay_katmanli`, `donem_hafizasi`,
      `sinyal_on_ayar`, `ekstre_hareketleri`, `satis_gunu_kuru`,
      `hafta_sonu_yurt_ici_seri`, `canli_etkinlik_dakikalik`
      (`kayit_hunisi` senin kararın). `tur_secici_izgara`,
      `mevduat_banka_secici`, `genel_arama`, `portfoy_dagilim_cubugu`,
      `donem_hafizasi` 2026-10-20'de koddan kalktı; Console'da eski
      sürümler için `true` kalır. TestFlight'ta hiç açık olmamış biri
      varsa açmadan önce bir dene.
- [ ] Sunucu `premium_ayar.kapi_acik` **false** kalır (dokunma).
- [ ] App Store Connect'te sürüm sayfasındaki **"In-App Purchases and
      Subscriptions" bölümünü boş bırak**; `sandik_premium_aylik/yillik`
      "Prepare for Submission"da bekler. Paywall kapalıyken inceleyici ürünü
      bulamaz → ret riski.
- [ ] **Mağaza sayfası (2026-10-11 ASO denetimi):** görseller, video, etkinlik
      görselleri ve metinler tek yerde: `store_listing/final/` (README orada).
      1.1.6 sürüm sayfasında Türkçe **Keywords** alanını şununla değiştir
      (eskisi 104 bayttı, kripto yoktu):
      `sandik,borsa,bist,yatırım,döviz,dolar,kripto,tefas,kâr,zarar,tüfe,reel,getiri,birikim,varlık`
      Promotional Text'teki Eylül TÜFE'sini (%29,73) göndermeden TÜİK'le teyit et.
- [ ] **"Diller: İngilizce" düzeltmesi build ister:** `Info.plist`'e
      `CFBundleLocalizations` (tr, en) eklendi (`store/set-d-ekran-goruntuleri`
      dalı). Mağazaya giden 1.1.6 build'i bu değişiklikten ÖNCE alındıysa sayfa
      bir sonraki build'e kadar "İngilizce" der — mümkünse dalı main'e alıp
      gönderilecek build'i ondan üret.
- [ ] Kontrol: admin OLMAYAN hesapta paywall, kilit, "Premium" yazısı, ƒx,
      Raporlar, X-Ray görünmez; mum/EMA/aralık görünür. Admin hesabın
      (`yonetici`) Premium ekranları paywall kapalıyken de görür; kendi
      hesabınla bakıp yanılma.

**B. Paywall'ı açma (GİB yazısı + hesap hazır olunca)**

2026-11-01 (yasin: "rc flagleriyle yönetmemeye çalışalım"): paywall artık
Remote Config'le açılmaz. 1.1.7 build 1785274601'den itibaren kodda açık (iOS; Android
RevenueCat kurulunca), acil kapatma sunucuda (0172). **Hediye yok** (yasin
2026-11-01 22:53: eski kullanıcı da yeni gibi görür): hediye SQL'i ve kesim adımı
kalktı; `erken_kullanici_hediyesi_ver` ve `hediye_kesim` kolonu durur, uygulama okumaz.
Güncel adım listesi tek yerde: `/mnt/project-files/paywall/acilis_listesi_1.1.7.md`.

1. [ ] Yeni 1.1.7 build'ini gönderirken "In-App Purchases and Subscriptions" bölümüne iki
       ürünü ekle; demo hesabı sıradan hesap (kilitleri görür); inceleme notu:
       Profil › Sandık Premium.
2. [ ] Apple onaylayınca Release → en son
       `update public.premium_ayar set kapi_acik = true;` (Frankfurt).
3. [ ] Acil kapatma (ilk satıştan sonra):
       `update public.premium_ayar set acil_kapali = true, kapi_acik = false;`
       → kilitler kalkar, ödeyenin hakkı korunur.
4. [ ] Balina/hacim radarı herkese açılacaksa `kripto-hacim-saatlik` işini
       yeniden saatliğe al (0164 onu paywall kapalıyken 6 saate indirdi):
       Claude'a "kripto hacmini saatliğe döndür" de, yeni migration yazar.

**C. Tokyo → Frankfurt geçişi (1.1.6 mağazaya çıktıktan sonra)**

Plan ve runbook: [`docs/SUPABASE_FRANKFURT_TASIMA.md`](docs/SUPABASE_FRANKFURT_TASIMA.md)
("Açılış yol haritası", K2–K5). 1.1.6 köprü sürümüdür: iki sunucunun adresini
taşır, hangisine bağlanacağını RC `sunucu` (`tokyo` | `frankfurt`) söyler;
geçişte mağaza onayı gerekmez.

- [ ] **K2:** 1.1.6 mağazada; RC `sunucu = tokyo`, `min_build_ios/android = 0`.
      Geçiş şartı: Analytics'te 1.1.6 payı ≥ %90 **veya** 7 gün; çökmesiz
      oturum ≥ %99.
- [ ] **K3 prova:** veri kopyası → Frankfurt; RC koşuluyla yalnız senin
      cihazın `frankfurt`; rakamlar Tokyo ile birebir mi bak, sonra Frankfurt
      boşaltılır.
- [ ] **K4 geçiş gecesi** (hafta sonu 02:00–04:00, ~1 saat): Tokyo cron'ları
      kapat → Tokyo'yu istemcilere kapat → son veri kopyası → Frankfurt
      cron'ları aç → RC `sunucu = frankfurt` + `min_build_* = 1.1.6 build` →
      duman testi (Claude). Geri dönüş 24 saat: `sunucu = tokyo`.
- [ ] **K5:** GitHub secret'ları Frankfurt'a, varsayılan `frankfurt` derlenir,
      yasal metinde veri ülkesi, Tokyo silinmez (yedek).
- Sıra: paywall açılışı ile geçiş aynı haftaya denk gelmesin; geçişte
  kullanıcı bir kez yeniden giriş yapar.

## ⏳ 2026-10-10 Premium seti netleşti + PAYWALL AÇILIŞ GÜNÜ (tek liste, migration 0142)

Senin kararların (10 Ekim akşam): varlığı güncelle ücretsiz; mum, aralık
seçici, EMA50, EMA200 ücretsiz; kendi göstergeni yaz (Pine) Premium; sinyalde
en yaygın 3 gösterge (RSI, MACD, Bollinger) ücretsiz ve bildirimi de gelir
ama tür başına günde 1 kez ("limitli sayıda"); kalan 5 gösterge, gösterge
periyotlarını değiştirmek ve sınırsız bildirim Premium; alarm sınırında
paywall. Ayrıntı ve ekranlar PR'daki artifact'te.

**Bu listedeki sıra zorunlu.** Aşağıdaki eski bölümlerde dağınık duran
açılış adımlarının (0116, 0126, 0130 bölümleri, `SINYAL_UCRETSIZ_*`
secret'ları) yerine BU geçer.

- [ ] Birleştirmeden sonra **Supabase deploy** (hedef `ikisi`): migration
      **0142** + fonksiyonlar `analyze-signals` ve `calendar-nudge`. 0142
      yalnız ekler (`signal_preferences.parametreler` kolonu, hediye
      hatırlatma defteri ve cron'u); hiçbir kullanıcının sinyali ya da
      bildirimi değişmez. Sıra serbest.
- [ ] Kontrol: `select jobname, schedule, active from cron.job where jobname = 'calendar-nudge-premium-hediye';`
      → Tokyo'da `active = true`, Frankfurt'ta `false`.

- [ ] **Şimdiki sandbox testin için (açılıştan önce):** hediye koruması
      yüzünden, `premium_hediye_kesim` boşken hak satırı olmayan hiçbir
      hesap kilit görmez. TestFlight koşulunda `premium_hediye_kesim` =
      test hesabının açıldığı günden ÖNCEKİ bir tarih yaz (ör.
      `2026-10-01T00:00:00+03`); o hesap kilitleri görür, satın almayı
      deneyebilirsin. Koşulsuz (herkese) değeri boş kalsın.

**Açılış günü (ödeme hazır olunca):**

1. [ ] **Hediyeyi ver** (Supabase SQL Editor, önce Tokyo sonra Frankfurt —
       iki sunucu birebir):
       `select public.erken_kullanici_hediyesi_ver('<KESİM>', 90, 14);`
       `<KESİM>` = açılış anı, ör. `2026-11-01T00:00:00+03`. Dönen sayı
       yaklaşık kayıtlı kullanıcı sayın olmalı.
2. [ ] **Aynı kesimi Remote Config'e yaz:** `premium_hediye_kesim` (String)
       = `2026-11-01T00:00:00+03` (1. adımdaki değerin AYNISI). Uygulama
       bu tarihten eski hesapta hak satırı göremezse kilit göstermez; kesim
       boşsa hak satırı olmayan HERKES (yeni hesaplar dahil) kilitsiz kalır
       ve paywall hiçbir şey satmaz. Kesim SQL'dekinden geç olursa arada
       kaydolanlar hediyesiz ama kilitsiz kalır; erken olursa sorun yok.
3. [ ] **`paywall_enabled`** (Remote Config): önce yalnız TestFlight
       koşulu. Admin OLMAYAN iki hesapla bak:
       · kesimden ÖNCE açılmış hesap → her şey açık, Profil'de "Hediye
         Premium … tarihine kadar" satırı;
       · kesimden SONRA açılmış yeni hesap → kilitler görünür (ƒx, sinyalde
         5 gösterge + periyot + bildirim, Raporlar, X-Ray…), 11. varlıkta
         formun üstünde sınır satırı, 21. alarmda Premium düğmeli uyarı.
       Sonra %20, sonra herkes.
4. [ ] **En son sunucu kapısı:** `update public.premium_ayar set kapi_acik = true;`
       (iki sunucu). Önce açılırsa uygulama kilit göstermeden sunucu radar
       notunu keser ve ücretsiz kullanıcının bildirimini günde 1'e, üç
       göstergeye indirir. Günlük sayı Supabase secret
       `SINYAL_UCRETSIZ_SLOT` ile değişir (koymazsan 1); Remote Config
       `free_signal_slots_per_day` aynı sayıya ayarlanmalı (varsayılan 1).
5. [ ] Mağaza abonelik açıklamasındaki Premium listesini paywall'daki
       listeyle eşle (Premium: 5 ileri gösterge + periyot + sinyal bildirimi,
       kendi göstergen, aylık/yıllık rapor + PDF/Excel, temettü tahmini,
       X-Ray + masraf dökümü, radar ayrıntısı, haftalık notun tamamı, AI
       ekstre, çoklu portföy, sınırsız varlık/takip/alarm, 5 seri, ortak).

**Acil durum:** bir şey ters giderse Remote Config `premium_enabled` =
`false`. Artık kilitleri KALDIRIR (eskiden ödeyenler dahil herkesi
kilitliyordu); satın alınmış haklar korunur. Paywall'u tamamen gizlemek
istersen `paywall_enabled` = `false`.

**Hediye bitişi:** 80. günde (bitişe 10 gün kala, 12:15) "Premium hediyen
bitiyor" bildirimi kendiliğinden gider; abone olmuş kullanıcıya gitmez,
kişi başına bir kez.

- Bilerek yapılmayan: varlığı güncelle ücretsiz ama `goz_alici` bayrağının
  arkasında kaldı — TestFlight'taki "varlık silinmiyor" sorusu ("Varlığı
  düzeltme amaçlı güncelleme" thread'i) çözülmeden güncelleme (silip yeniden
  ekler) herkese açılmasın.

## ⏳ 2026-10-10 Kendi göstergeni yaz (migration 0141, Premium, yeni bayrak YOK)

Senin isteğin: "traderlar TradingView'e kendi kodlarını ekleyerek kendi
göstergelerini kullanabiliyorlar; zaman aralığıyla kombine, paywall
arkasında." + "benzeri değil, birebir Pine olsun." Varlık grafiğinde `ƒx`
çipi → "Göstergelerim": TradingView'deki Pine Script kodunu (v4/v5/v6)
olduğu gibi yapıştır ya da şablondan başla (EMA kesişimi, RSI, Bollinger,
MACD, Yükseliş serisi), grafikte aç/kapa. Betik telefonda kendi
yorumlayıcımızda çalışır, sunucu yalnız metni saklar (en fazla 20.000
karakter). Hisse, döviz, altın, emtia ve kriptoda betik gerçek mumlarda
(açılış/yüksek/düşük/hacim) ve mum grafiğinin seçili aralığında çalışır;
ATR/Supertrend gibi göstergeler veri bulur. Fon/BES/eurobondda yalnız
kapanış vardır. Bilerek çalışmayan: başka sembol/aralıktan veri, diziler,
import; label/line/box/table ve bgcolor çalışır ama çizilmez. Görünürlük EMA/Mum ile aynı:
`paywall_enabled` kapalıyken yalnız admin, açıkken herkes (ücretsizde
kilitli; mum/EMA 2026-10-10'dan beri ücretsiz, kilit yalnız `ƒx`'te).

- [ ] Birleştirmeden sonra **Supabase deploy** (hedef `ikisi`): migration
      **0141**. Fonksiyon/secret YOK. 0141'den önce admin hesabında çip
      görünür ama liste "yüklenemedi" der (tablo yok); grafik etkilenmez.
- [ ] Kontrol: `select count(*) from pg_policies where tablename = 'kullanici_gostergeleri';` → 4.

## ⏳ 2026-10-10 Mum grafiğinde aralık seçici (gerçek OHLC, Premium)

Senin isteğin: "mum grafik de TradingView'deki gibi çalışmalı: 1 dk, 1 saat,
4 saat, günlük, haftalık, aylık". Varlık sayfasında MUM açıkken aralık
seçicisi çıkar; mumlar artık sağlayıcının gerçek açılış/en yüksek/en düşük/
kapanışı (hisse, döviz, altın, emtia Yahoo; kripto Binance). Fon, BES ve
eurobond günde tek fiyat yayımladığı için yalnız gün/hafta/ay. Yeni bayrak
yok: MUM'la aynı görünürlük (`paywall_enabled` ya da admin). 2026-10-10
akşamından beri mum, aralık ve EMA ücretsiz (yukarıdaki "Premium seti
netleşti" bölümü).

- [ ] Birleştirmeden sonra **Supabase deploy** (hedef `ikisi`): yalnız
      fonksiyon `kripto-seri`. Migration ve secret YOK. Sıra serbest:
      eski uygulama yeni alanı göndermez, yanıtı birebir aynı; yeni uygulama
      fonksiyon gitmeden önce kriptoda kapanıştan türetilen muma düşer.

## ⏳ 2026-10-10 Varlığı güncelle (bayrak `goz_alici`, ücretsiz)

Senin isteğin: "eklenen varlığın direkt düzeltme amacıyla varlık güncelleme
eklemeliyiz … silme ve yeniden ekleme gibi davranması gerekmektedir."
Portföy kartını sola kaydırınca Sil'in yanında **Güncelle**, varlık
sayfasının üst çubuğunda kalem ikonu. Form pozisyonun net miktarı,
ortalama maliyeti ve ilk alış tarihiyle dolu açılır; üstte "N hareket
silinir, yerine tek kayıt kalır" uyarısı, kayıtta sayılı onay. Arkada
yeni sunucu yolu YOK: Sil + Ekle (ekleme düşerse silme geri alınır).
Migration yok, deploy yok.

- [ ] Görmek için Remote Config'te `goz_alici` açık olmalı. Senin
      kararınla (2026-10-10 akşam) Premium DEĞİL: bayrak açıkken herkes
      görür. Aynı turda kaydırmadaki **Taşı** yalnız ikinci (adlandırılmış)
      portföyü olana görünür; tek portföylü kullanıcıda taşıyacak yer yok.
      Sil akışı #159 sonrası gerçek Portföy ekranında test edildi
      (`test/portfoy_kaydirma_eylemleri_test.dart`), bozulma yok.

## ⏳ 2026-10-10 Borsadaki tüm hisseler, liste her gün sunucudan (migration 0139)

Senin isteğin: "eksik varlık olmasını istemiyorum, borsada işlem gören tüm
hisseler olmalı". #155 gömülü listeyi borsanın tamamına (628) çıkardı; bu
değişiklikle liste sunucuda tutulur ve `bist-hisse-katalog` her sabah TR
07:40'ta borsadan tazeler (yeni halka arz ertesi sabah seçilebilir,
uygulama güncellemesi beklemez). Uygulama listeyi açılışta okur, telefonda
saklar; sunucuya ulaşamazsa gömülü listeye düşer. Bayrak yok: eski
sürümler tabloyu hiç okumaz.

- [ ] Birleştirmeden sonra **Supabase deploy** (hedef `ikisi`): migration
      **0139** + fonksiyon `bist-hisse-katalog`. Yeni secret YOK
      (`INFLATION_FETCH_CRON_SECRET` paylaşılır). Frankfurt'ta cron kapalı
      kurulur (0119 kuralı).
- [ ] İlk tur (Tokyo): `select public.trigger_bist_hisse_katalog();` →
      kontrol: `select count(*) filter (where aktif), count(*) filter (where xu100), max(guncellendi) from public.bist_hisse;`
      (≈630 / 100 / bugün).

## ⏳ 2026-10-10 Çoklu hesap ve hesaplar arası geçiş (migration 0137, bayrak `coklu_hesap`, ücretsiz)

Senin isteğin: "hesap ekleme ve aralarında session switch, Instagram'daki
gibi". Profil başlığı hesap adına döner ("yasin ⌄"); dokununca (ya da
Profil sekmesine uzun basınca) "Hesaplar" sayfası: aktif hesap ✓, diğerleri
tek dokunuşla geçiş, "Hesap ekle" (mevcut hesap açık kalır, en fazla 5).
Çıkışta "X hesabından çık / Tüm hesaplardan çık". Giriş ekranında "Bu
cihazdaki hesaplar". Hesap değişince uygulamanın bütün durumu baştan kurulur
— bir hesabın verisi ötekine geçmez (`test/coklu_hesap_test.dart` bekçisi).
Senin kararınla (2026-10-10 akşam: "session switch özelliği de premium
olmamalı") ekleme ve geçiş ücretsiz: bayrak açıkken herkes görür, paywall
destesinde ve Premium tablosunda hesap satırı yok. Pasif hesabın bildirimi de gelir, başlıkta hesap adıyla
("cirali_holding · THYAO alım sinyali"); dokununca o hesaba geçer.

- [ ] Birleştirmeden sonra **Supabase deploy** (hedef `ikisi`): migration
      **0137** + fonksiyonlar `analyze-signals`, `check-price-alerts`,
      `daily-brief`, `weekly-summary`, `calendar-nudge`, `temettu-yakala`,
      `send-partner-invite-push` (paylaşılan `_shared`
      değişti → fonksiyonların tümünü dağıtmak en güvenlisi).
      0137 yalnız ekler (yeni tablo + 3 RPC); `user_push_tokens`'a
      dokunmaz. Sıra önemsiz: fonksiyon RPC'yi bulamazsa ek satır boş döner.
      Sonra `python tool/sema_esitlik.py` → ŞEMA EŞİT.
- [ ] Firebase Remote Config: **`coklu_hesap`** (Boolean, varsayılan
      `false`), TestFlight koşulunda `true`. Kapalıyken uygulama birebir
      bugünkü.
- [ ] TestFlight'ta dene: Profil › başlık › Hesap ekle → ikinci hesapla gir
      → başlıktan geri geç (ağ açıkken ~1 sn). Diğer hesabın sinyal/alarm
      bildirimi başlıkta hesap adıyla gelmeli. Tek aktif cihaz kuralı
      (0098) korunur: hesabı başka telefonda açarsan bu cihazdaki satırı
      "Tekrar giriş gerekli" olur.
- [ ] Bilgi: RevenueCat Premium'u Apple/Google hesabına bağlı; bir hesapta
      alınan Premium "satın alımı geri yükle" ile öteki hesaba
      taşınabilir (RevenueCat "transfer" davranışı). Kurulumda
      "Restore behavior" ayarını seçerken bunu göz önüne al.

## ⏳ 2026-10-10 Ortak hangi portföyleri görür (migration 0135, bayrak `coklu_portfoy`, Premium)

Senin isteğin: "çoklu portföyde ortağıma hangisinin gözükeceğini
seçebilmeliyim" + revizyon (11:39): ortak paylaştıklarını TEK LİSTE görür,
birden çok portföyün olduğunu bilmez, ana sayfa kartı değişmez, yeni yüzey
Premium. Profil › Ortaklarım kartında "Görebildiği portföyler · Hepsi ›" →
alt sayfa "Ayşe neyi görsün?" (Hepsi / Seçtiklerim + portföy başına
anahtar). Portföyler ekranında her satırda "Ayşe görüyor / görmüyor".
`paywall_enabled` açıkken Premium olmayan kullanıcı satırı kilitli görür
(mevcut seçim yazar, dokununca paywall). Ortak tarafında HİÇBİR yazı yok:
paylaşılan lotlar tek liste, portföy adı/sayısı gitmez. Sınır sunucuda
(RLS, süzgeç API'de görünmeyen `ozel` şemasında): gizli portföyün lotu,
portföy adları, paylaşım satırı ve gizli lota bağlı BES/mevduat sözleşmesi
ortağın telefonuna hiç gitmez; sabah brifingindeki "ortağın N varlık
ekledi" sayımı da gizliyi saymaz.

- [ ] Önce 0133 iki sunucuda olmalı (aşağıdaki ORTAK SIRA). Sonra
      **Supabase deploy** (hedef `ikisi`): migration **0135** + fonksiyon
      `daily-brief`. 0135 yalnız ekler: satır yoksa ortak bugünkü gibi her
      şeyi görür. Tek fark: ortak artık portföy ADLARINI okuyamaz (0133'te
      açılmıştı, istemci hiç okumuyordu). Sonra `python tool/sema_esitlik.py`
      → ŞEMA EŞİT.
- [ ] ⚠️ `coklu_portfoy` bayrağını **0133 VE 0135** iki sunucuda da
      uygulandıktan sonra aç.
- [ ] TestFlight'ta iki hesapla dene (sen + ortak hesabı): Portföyler'de
      "Çocuğum için" aç, içine bir varlık koy → Profil › Ortaklarım › Ayşe ›
      Görebildiği portföyler → Seçtiklerim → "Çocuğum için"i kapat → Kaydet.
      Ortak hesapta ana sayfayı yenile → senin kartında o varlık ve tutarı
      yok, kalanlar tek liste. Hepsi'ne dön → geri gelir.
- Bilinen sınırlar: Yarış/Zirve sunucu anlık görüntüleri kullanıcı
  TOPLAMINDAN kalır (ayrı açık rıza; ortak orada yalnız yüzde görür).
  Ortaklar arası Yarış cihazda ölçüldüğü için yalnız paylaşılan kısmı
  karşılaştırır. Ham API'yi elle sorgulayan bir ortak, paylaşılan lotta
  `portfoy_id` kimliğini (ad değil, rastgele uuid) görebilir; uygulama bunu
  siler. Tam kapanış eski sürümler düşünce (TECHNICAL_DEBT).
- Yasal metin: değişiklik yok — yeni veri, alıcı ya da amaç yok; tersine
  ortağa giden veri daralıyor.

## ⏳ 2026-10-10 Portföyler arası kısmi aktarım (migration 0136, `coklu_portfoy`, Premium)

Senin isteğin: "premiuma özel, portföyler arası klonlama aktarım". Klon
yapılmadı: aynı varlık iki portföyde birden olunca ana sayfa toplamı iki
kez sayardı. Onun yerine Taşı akışına miktar adımı geldi: "Tamamı"
(bugünkü taşıma, ücretsiz) ya da "Bir kısmı" (Premium). Kısmi aktarımda
pozisyonun her alımı, satışı ve temettüsü aynı oranla bölünür; ortalama
maliyet, tarih ve getiri iki portföyde de aynı kalır, toplam değişmez.
BES/mevduat sözleşmeli pozisyonlar bölünmez (miktar sorulmaz).

- [ ] **Supabase deploy** (hedef `ikisi`): migration **0136** (0133'ten
      sonra; 0135 ile aynı turda olabilir). Yalnız ekler: yeni RPC
      `pozisyon_kismi_aktar` + 0095 giriş anı tetikleyicisine "bölmede
      Yarış giriş anını koru" dalı (ayar yokken birebir eski davranış).
      Sonra `python tool/sema_esitlik.py` → ŞEMA EŞİT.
- [ ] TestFlight'ta dene: Portföy › bir pozisyon › Taşı → Çocuğum için →
      Bir kısmı → 8 yaz → Aktar. Emeklilik'te 12, Çocuğum için'de 8 kalır;
      ikisinde de ortalama maliyet aynı, Tümü'de toplam değişmez. Premium
      olmayan hesapta "Bir kısmı" kilitli, Tamamı çalışır.
- Bilinen: Premium kapısı istemcide (sunucuda `premium_ayar.kapi_acik`
  kapalıyken herkes kendi verisini bölebilir; zararı yok, kendi defteri).

## ⏳ 2026-10-10 Tek PR: olgun Premium + Fon X-Ray + çoklu portföy — ORTAK SIRA

Üç iş aynı PR'da main'e gider (dal `feat/premium-olgun`). Ayrıntı aşağıdaki
üç bölümde; burada yalnız ortak sıra. main'e birleşmek istemciyi mağazaya
götürür ama canlıdaki kullanıcı hiçbir şey görmez: her yeni yüzey
`paywall_enabled` (kapalı) ya da kendi bayrağı (`coklu_portfoy`,
`fon_xray_kalem`, kapalı) arkasında; yalnız admin hesabı görür.

- [ ] **Supabase deploy** (hedef `ikisi`, Frankfurt → Tokyo), migration
      sırası: 0130 (Koşullar 1.7) → 0131 (fon_dagilimlari + cron) → 0132
      (fon_kalemleri + cron) → 0133 (çoklu portföy) → 0134 (Koşullar 1.8).
      Hepsi yalnız ekler. Sonra `python tool/sema_esitlik.py`.
- [ ] **Edge function deploy** (iki sunucu): `analyze-signals` (yalnız
      Premium kapısı; `premium_ayar.kapi_acik` kapalıyken birebir eski),
      `fon-dagilim`, `fon-kalem-raporu` (ikincisi `FON_KALEM_ACIK` secret'ı
      olmadan hiçbir şey yapmaz).
- [ ] Admin hesabıyla TestFlight'ta üç bölümün deneme adımları.
- [ ] Kontrol (ayrı, bu PR'ın işi değil): X-Ray geliştirmesi sırasında fark
      edildi; mevcut `ekstre-esle` fonksiyonu `claude-sonnet-5-5` ile zorunlu
      `tool_choice` kullanıyor ve bu model zorunlu araç seçimine 400
      dönebilir. Canlıda ekstre yapay zekâ eşlemesi bayrak arkasında; açmadan
      önce bir ekstreyle dene, 400 görürsen düzeltilmeli.

## ⏳ 2026-10-10 Fon X-Ray (dal `feat/fon-xray`, migration 0131, 0132, 0134)

Senin isteğin: Premium'a "fonumun içinde ne var, param gerçekte nerede".
Araştırma: `tmp/arastirma/reports/Fon XRay veri kaynakları.md`. İki katman:

- **Katman B (açılmaya hazır):** TEFAS'ın günlük varlık sınıfı dağılımı.
  Varlık ekranında fon/BES kartı ("Fonun içinde ne var") + Performans ›
  Raporlar › **Portföy X-Ray** (fonların içi açılmış gerçek dağılım,
  dağılımı olmayan fonlar "X-Ray dışı"). Premium tek anahtarına
  (`paywall_enabled`) bağlı: paywall kapalıyken yalnız admin görür,
  canlıdaki kullanıcı hiçbir şey görmez.
- **Katman A (bayrak, varsayılan KAPALI):** KAP aylık Portföy Dağılım
  Raporu'ndan tek tek kalemler (ilk 10) ve fonlar arası örtüşme ("THYAO'yu
  3 yerden tutuyorsun"). PDF'ten yapay zekâyla ayıklanır; beş kontrolden
  biri düşerse o rapor hiç gösterilmez. İki ayrı anahtar: sunucuda
  `FON_KALEM_ACIK=1` secret'ı, istemcide `fon_xray_kalem` Remote Config.

Dağıtım sırası:

- [ ] PR'ı aç, CI yeşil olunca birleştir (push/birleştirme sende).
- [ ] **Supabase deploy** (hedef `ikisi`, Frankfurt → Tokyo):
      migration **0131** (`fon_dagilimlari` + cron `fon-dagilim` hafta içi
      TR 21:00, yedek ertesi sabah 07:30), **0132** (`fon_kalemleri`,
      `fon_kalem_taramasi` + cron `fon-kalem-raporu` ayın 8-12'si günde dört
      tur), **0134** (Koşullar 1.8, yalnız metin; "Onay sürümü" 1.6 kalır,
      kimseye yeniden sorulmaz). 0133 bu dalda YOK (başka dala ayrıldı);
      numara boşluğu bilinçli, iki dal birbirinin tablolarına dokunmuyor.
- [ ] **Fonksiyonlar** (iki sunucu): `fon-dagilim` ve `fon-kalem-raporu`.
      Yeni secret gerekmez: `fon-dagilim` mevcut `TEFAS_NAV_CRON_SECRET`
      (Vault `tefas_nav_cron_secret`), `fon-kalem-raporu` mevcut
      `PRICE_ALERTS_CRON_SECRET` (Vault `price_alerts_cron_secret`) ve
      `ANTHROPIC_API_KEY` kullanır. Kontrol: iki projede secret listesinde
      bu adlar var mı.
- [ ] İlk tur elle (iki sunucuda): `select public.trigger_fon_dagilim();`
      → ~30 sn sonra
      `select fon_tipi, count(*), max(tarih) from public.fon_dagilimlari group by 1;`
      (beklenen: YAT ~2.000, EMK ~390, BYF birkaç düzine; tarih son iş
      günü). Boşsa `net._http_response`'a bak (cron gateway tuzağı).
      İstersen önce kuru deneme: fonksiyonu `{"dry_run": true}` gövdesiyle
      çağır (yazmaz, ilk üç fonun örneğini döndürür).
- [ ] **Katman A'yı açmadan ÖNCE (hukuki, sende):**
      1. KAP ve TEFAS kullanım koşullarını TARAYICIDAN oku ve kaydet
         (araştırmada `/tr/kullanim-kosullari` 404, TEFAS sayfaları WAF
         arkasındaydı; birebir metin okunamadı). Belirsizse Takasbank
         (TEFAS) ve MKK'ya (KAP, kapdestek@mkk.com.tr) yazılı sor: "ücretli
         bir uygulamada, kullanıcıların tuttuğu fonlar için aylık Portföy
         Dağılım Raporu kalemlerini kaynak ve tarihle göstermek" serbest
         mi, KAP Veri Yayın Servisi lisansı mı gerekir, ücreti ne.
      2. ⚠️ Eski karar çelişkisi: `KapBaglantisi` (karar 7.1, 2026-09-30)
         "uygulama KAP verisi göstermez (lisans)" diyor. Katman A tam olarak
         KAP verisi gösterir. Bu yüzden kalem katmanı kod olarak hazır ama
         iki anahtarla kapalı; yanıt gelmeden açma.
      3. **YAPILDI (2026-11-13, 0184, Koşullar 1.13).** Açınca Kullanım Koşulları §7'deki Anthropic parantezi ("varlık
         notlarının yapay zekâ ile yazımı") "ve fon raporlarının okunması"
         diye genişletilmeli (kişisel veri gitmez; esaslı değil, yalnız
         Sürüm artar, yeni migration).
- [ ] Katman A açılışı: ayın 8'inden önce `FON_KALEM_ACIK=1` function
      secret'ı (iki proje), sonra Remote Config `fon_xray_kalem = true`
      (önce admin koşuluyla). Aylık model harcama tavanı
      `FON_KALEM_AYLIK_TAVAN_USD` (varsayılan 10 $), tur başına
      `FON_KALEM_TUR_USTU` (varsayılan 3 fon). Kontrol:
      `select durum, dogrulama->>'kontrol', count(*) from public.fon_kalemleri group by 1, 2;`
      Reddedilenlerin çoğu `metin_yok` (İş Portföy gibi metinsiz PDF) ya da
      `tefas` olmalı; `sema`/`metin` çoksa bana yaz.
- [ ] Bilinen sınır: KAP liste ucu günü 2.000 satırda kesiyor ve süzgeç
      kabul etmiyor (2026-10-10'da `fundCode`, `subjectList`, `index`
      denendi). Yoğun günün erken saatlerinde yayımlanan raporlar
      görünmeyebilir; yanıttaki `kesik_gunler` bunu söyler. O fonlar
      Katman B'de kalır.
- [ ] TestFlight'ta dene. Paywall koşullu açık, admin OLMAYAN test hesabı:
      fon varlık ekranında "Fonun içinde ne var Premium'da" kilit kartı
      (sayı yok); Performans › Raporlar'da "Portföy X-Ray" satırında kilit,
      açınca kilit kartı. Admin ya da Premium hesapla: fon ekranında
      yığılmış çubuk + sınıf listesi + "TEFAS · tarih"; BES fonunda da;
      Portföy X-Ray'de toplam ana sayfa toplamına yakın mı (fiyatı olmayan
      varlık ikisinde de dışarıda), fonlar sınıflara bölünmüş mü, dağılımı
      olmayan fon "X-Ray dışı" satırında adıyla mı. Paywall kapalı + admin
      olmayan hesapta HİÇBİR yeni yüzey görünmemeli.
## ⏳ 2026-10-10 Çoklu portföy (dal `feat/coklu-portfoy`, migration 0133, bayrak `coklu_portfoy`)

Olgun Premium setinin ertelenen 2. maddesi. Kullanıcı kendi varlıklarını
adlandırılmış portföylere ayırır ("Emeklilik", "Çocuğum için"); ücretsizde
yalnız Ana, Premium'da sınırsız. Portföy ve Performans'ta "Ben"in altında
portföy şeridi (Tümü / Ana / adlar / + Yeni portföy / yönet), Varlık Ekle ve
Toplu Ekle'de portföy seçimi, Portföy satırını sola kaydırınca "Taşı"
(bütün pozisyon geçmişiyle), yönetim sayfası (oluştur, yeniden adlandır,
sürükleyip sırala, sil → varlıklar Ana'ya döner).

Değişmeyenler (bilerek): ana sayfa toplamı ve Bugün kartı, hareketler,
widget, kilit ekranı (Live Activity), yıl özeti, Yarış/Zirve, ortak
görünümü ve Birlikte, bütün sunucu fonksiyonları KULLANICI TOPLAMI olarak
kalır. "Tümü" görünümü bugünkü hesabın aynısıdır.

Bayrak kapalıyken hiçbir yeni yüzey çizilmez, `portfoy_id` hiçbir isteğe
yazılmaz, portföy tablosu okunmaz; toplamlar, seriler ve ekranlar birebir
eski (testler: `gorunum_kapsami_test`, `coklu_portfoy_test`,
`coklu_portfoy_ui_test`).

- [ ] PR'ı aç, CI yeşil olunca birleştir (push/birleştirme sende).
- [ ] **Supabase deploy** (hedef `ikisi`): migration **0133** — yalnız
      ekler: `portfoyler` tablosu (RLS + GRANT, doğrulama bloğu), `assets`'e
      boş geçilebilir `portfoy_id` sütunu, bileşik FK (portföy silinince
      lotlar Ana'ya döner), eski sürümün lot bazlı satışı için miras
      tetikleyicisi. Eski sürümler etkilenmez; bayrak kapalı kaldıkça yeni
      sürüm de etkilenmez. Sonra `python tool/sema_esitlik.py` → ŞEMA EŞİT.
- [ ] ⚠️ **Remote Config `coklu_portfoy` (Boolean, varsayılan `false`)
      ANCAK 0133 İKİ sunucuda da uygulandıktan sonra açılır.** Bayrak hem
      görünürlüğü hem yazımı açar: sütun olmayan sunucuya `portfoy_id`
      giderse o kullanıcının BÜTÜN varlık yazımları PGRST204 alır.
      Görünürlük ayrıca paywall'a bağlı: paywall kapalıyken yalnız admin
      görür (Premium özelliklerinin tek anahtar kuralı).
- [ ] TestFlight'ta dene (önce admin hesabı, bayrak koşullu açık):
      Portföy → şeritte "+ Yeni portföy" → "Emeklilik" oluştur (seçili
      gelir, liste boş) → Varlık Ekle'de "Portföy: Emeklilik" seçili →
      bir hisse ekle → Emeklilik'te görünür, Ana'da görünmez, Tümü'de
      görünür. Aynı hisseyi Ana'ya da farklı fiyattan ekle → Tümü'de satırı
      kaydırıp Sat → "Hangi portföydeki pozisyon?" sorulur → Emeklilik'i
      seç → miktar sınırı Emeklilik'in miktarı. Performans'ta Emeklilik
      seçiliyken grafik/özet yalnız o portföy; Tümü'ye dön → rakamlar eski.
      Ana sayfa toplamı, widget ve kilit ekranı HİÇ değişmez. Satırı
      kaydır → Taşı → Ana → hareketleriyle Ana'ya geçer. Yönet → Emeklilik'i
      sil → "N kayıt Ana portföye döner" → varlıklar Ana'da, toplam aynı.
      Sonra admin OLMAYAN, Premium olmayan test hesabıyla (paywall koşullu
      açık): "+ Yeni portföy" paywall'u açar, deste "Portföy" kartıyla
      başlar.
- Bilinen v1 sınırları (TECHNICAL_DEBT.md "Çoklu portföy v1 sınırları"):
  kısmi taşıma yok; ortak portföyleri görmez; portföy başına yıl özeti ve
  widget yok; eski sürümden pozisyon satırıyla yapılan satış Ana'ya düşer;
  aynı sembol iki portföydeyse Tümü'nün açık maliyeti havuz ortalamasıdır.
- Yasal metin: değişiklik yok. Portföy adı mevcut "portföy verisi"
  kapsamında, yeni alıcı yok (ortak zaten bütün lotları görüyordu);
  Koşullar §2A'nın "ör." listesi kapsayıcı (başka dal 0134'te Koşullar
  1.8'i yazıyor, çakışma olmasın diye dokunulmadı).

## ⏳ 2026-10-10 Olgun Premium seti (dal `feat/premium-olgun`, migration 0130)

Senin kararın: "varlık gösterge sinyali tamamen Premium'a geçsin; premium
özellik setini olgun hâle getirelim; pinti görünmeyelim ama ödeyene
karşılığını verelim." Hepsi TEK anahtar `paywall_enabled` arkasında. Paywall
kapalı kaldıkça canlıdaki kullanıcıda hiçbir şey değişmez; yeni yüzeyler
(yıllık rapor, temettü tahmini, masraf dökümü, Raporlar kapısı) yalnız admin
hesabında görünür.

Paywall açılınca Premium'da olanlar: sınırsız varlık (ücretsiz 10), teknik
sinyallerin TAMAMI (panel, 8 gösterge, bildirim, sinyal ayarları), yıllık
kâr/temettü/stopaj/masraf raporu (PDF + Excel), portföyü PDF/Excel dışa
aktarma (Ayarlar; JSON indirme herkese açık kalır), 12 aylık temettü
tahmini, kalem kalem masraf dökümü (toplamlar ücretsiz), aylık rapor
(artık gerçekten kilitli; eskiden ekran ücretsiz açılıyordu, paywall
tablosu yanlış söylüyordu), radar ayrıntısı, ekstre yapay zekâ, 5 seri,
birden fazla ortak. Ücretsizde gevşeyenler: takip listesi 5 → 10, fiyat
alarmı 3 → 20, BES sözleşmesi kotada tek varlık (üç fon üç değil).

⚠️ **Kırıcı (paywall açıldığı gün):** ücretsiz kullanıcı teknik sinyali
kaybeder: varlık ekranında panel yerine kilit kartı, zilde sinyal satırı
yok, bildirim gelmez. Kayıtlı sinyal tercihleri silinmez, Premium'da aynen
döner. Erken kullanıcı hediyesi (90 gün) bu geçişi yumuşatır; açılışta İLK
o koşmalı.

- [ ] PR'ı aç, CI yeşil olunca birleştir (push/birleştirme sende).
- [ ] **Supabase deploy** (hedef `ikisi`): migration 0130 (Koşullar 1.7,
      yalnız metin ekler; "Onay sürümü" 1.6'da kaldı, kimseye yeniden
      sorulmaz) + `analyze-signals` fonksiyonu. Fonksiyon
      `premium_ayar.kapi_acik` kapalıyken birebir eski davranır; erken
      dağıtmak güvenli.
- [ ] Açılış sırası (değişmedi, kapının görevi büyüdü):
      `select public.erken_kullanici_hediyesi_ver('<kesim>', 90, 14);` →
      `paywall_enabled` (Remote Config, yayılsın) →
      `update public.premium_ayar set kapi_acik = true;`. Kapı artık
      sinyali de keser: açıkken yalnız Premium (hak ya da admin) sinyal alır.
      ~~`SINYAL_UCRETSIZ_VARLIK`~~ 2026-10-10'da koddan kalktı;
      `SINYAL_UCRETSIZ_SLOT` isteğe bağlı (yoksa 1). **Güncel sıra: en
      üstteki "PAYWALL AÇILIŞ GÜNÜ" listesi.**
- [ ] Remote Config: `free_price_alert_limit` ya da `paywall_watchlist_limit`
      Console'da elle girildiyse yeni varsayılanları (20, 10) ezer; sil ya da
      20 / 10 yap.
- [ ] TestFlight'ta dene (paywall koşullu açık, admin OLMAYAN test hesabı):
      varlık ekranında "Teknik sinyaller Premium'da" kartı; Ayarlar › Sinyal
      ayarları kilitli; Performans › Raporlar'da Yıllık rapor ve Temettü
      tahmini satırlarında kilit; masraf kartında "… kalemlik döküm
      Premium'da". Sonra Premium (sandbox) ya da admin hesabıyla: Yıllık
      rapor → PDF ve Excel paylaş (kendine e-postayla gönder; Excel'de
      tutarlar toplanabilir sayı mı, PDF'te ı/ş/ğ doğru mu), Ayarlar ›
      Portföyü dışa aktar, Temettü tahmini ay çubukları.
- [ ] Paywall açılınca mağaza abonelik açıklamasındaki Premium listesini
      paywall'daki listeyle eşle.
- Ertelenen (TECHNICAL_DEBT.md): fon X-Ray (TEFAS dağılım ucu
  `dagilimSiraliGetirT` 2026-10-10 araştırmasında bulundu; v1 senin
  onayını bekliyor). Çoklu portföy aynı gün ayrı dalda yapıldı
  (`feat/coklu-portfoy`, yukarıdaki bölüm).

## ⏳ 2026-10-09 Mevduat: banka listesi, faiz önerisi, not (0129, `mevduat-faiz`)

Senin isteğin: banka listesi yasal + ücretsiz kaynaktan, performansı
etkilemeden; seçilen bankanın aylık/yıllık brüt faizi varsayılan, müşteriye
özel oran değiştirilebilir; mevduata not. TEK bayrak `mevduat_banka_secici`.

- Kaynak kararı: bankaya özel tabela faizini yasal ve ücretsiz veren kaynak
  yok. Faiz önerisi TCMB'nin haftalık **ağırlıklı ortalaması** (vade
  dilimine göre, EVDS). Formda "Piyasa ortalaması (TCMB, … haftası),
  bankaya özel değil" yazar. TCMB oranı bileşik; forma vadeye göre basit
  yıllığa çevrilmiş olarak girer (32 günde %45 bileşik ≈ %37,8 basit).
- Logo yok, harf rozeti var (marka hakkı / App Review 5.2). Banka adı sorun değil.
- Katılım bankasında kâr payı önceden belli olmadığı için öneri yazılmaz.
- Not, mevduatın anapara kaydına yazılır; Portföy kartındaki NOTLAR'da görünür.
  Şema değişmedi.
- [ ] Dağıtım (Claude, birleşince): 0129 + `mevduat-faiz`, iki sunucu. Yeni
      secret YOK (EVDS anahtarı ve TÜFE cron secret'ı kullanılır).
- [ ] İlk tur (Claude, dağıtımdan sonra; SQL Editor'da da olur):
      `select public.trigger_mevduat_faiz();` → birkaç saniye sonra
      `select vade_dilimi, seri_kodu, yillik_faiz, veri_tarihi, durum from public.mevduat_faiz_ortalama;`
      Beş satırda `durum = ok` ve %30–50 bandında faiz görmeliyiz. `seri_bos`
      çıkan satırın seri kodu TCMB'de farklıdır; doğru kod EVDS katalogundan
      okunup tek UPDATE ile düzeltilir (deploy gerekmez). O satır düzelene
      kadar o vadede öneri yazılmaz, form bugünkü gibi boş gelir.
- [x] ~~Remote Config'e `mevduat_banka_secici` (Boolean, varsayılan `false`,
      TestFlight koşulu `true`).~~ Bayrak 2026-10-20'de koddan kalktı. İlk tur `ok` vermeden açma: liste gelir ama
      faiz önerisi boş kalır.
- [ ] TestFlight'ta dene: Varlık Ekle → Mevduat → Banka alanına dokun →
      listeden seç; faiz ve aylık dolsun; vadeyi değiştir, faiz değişsin;
      kendi oranını yaz, banka/vade değişince üstüne yazılmasın; not yaz,
      kaydet, Portföy'de kartı açınca NOTLAR'da görünsün.

## ⏳ 2026-10-09 Sıralama asgari süresi ayarlanabilir + edinme tarihinden (0128)

Senin kararın: "30 günü parametrik yapalım, 30 gün ilk varlığın edinme
tarihinden sayılsın". Neden: Zirve havuzu 4'te kalıyordu; rıza veren 6
kişinin 2'si yalnız bu şarta takılıyordu (biri geçmişini içe aktarmıştı,
sayaç uygulamaya giriş gününden başlıyordu).

- Süre `siralama_ayar` tablosunda (varsayılan 30). Değiştirmek için SQL
  Editor'da iki sunucuda da (ya da yeni migration):
  `update public.siralama_ayar set asgari_olcum_gun = 14, guncellendi = now();`
  Sunucu bir sonraki snapshot'ta, uygulama bir sonraki açılışta okur.
- Sayaç ilk varlığın edinme tarihinden (`added_date`) başlar. Getiri hâlâ
  hile kuralıyla ölçülür: 3 günden eski tarihli girilen kaydın getirisi
  girildiği günden sayılır (dipten kazanç yazılmaz). Yani içe aktaran
  kullanıcı hemen sıralamaya girer ama ilk günlerde kısa bir dönemle
  ölçülür.
- Kapsam: Zirve, genel yüzdelik ve ortaklar arası Yarış aynı süreyi kullanır.
- Eski sürüm: RPC'yi bilmeyen build 30 günle devam eder; sunucu tablo
  yoksa 30'a düşer. Sıra: önce 0128, sonra `leaderboard-snapshot`.
- [ ] Dağıtım (Claude, birleşince): 0128 + `leaderboard-snapshot`, iki sunucu.

## ⏳ 2026-10-09 Göz alıcılık paketi A: varlık rozeti + akan rakam (dal `claude/project-thread-a743z9`)

Rapor: "sandık Cazibe Raporu" (https://claude.ai/artifact/8Wuo6BMHugYnb2Z6LbC5RU),
seçim "A · Sayılar". Sunucu değişikliği ve migration yok. Ana ekran toplam
kartına dokunulmadı.
- [ ] Remote Config'e `goz_alici` (Boolean, varsayılan `false`, TestFlight
      koşulu `true`). TEK bayrak; sonraki göz alıcılık paketleri de buna
      bağlanır. Açınca: Portföy listesinde ve hareketlerde hisse/fon/kripto
      satırında tür ikonu yerine sembol (ASE, DLY, BTC) rozeti; varlık
      sayfasındaki büyük fiyatta ve Portföy küçük halkasının ortasında
      değişen hane döner, ₺ ve kuruş küçük ve soluk. (Küçük halka
      2026-10-20'den beri koşulsuz; `portfoy_dagilim_cubugu` kalktı.)
- [ ] TestFlight'ta dene: piyasa açıkken bir hisse sayfasında fiyat yenilenince
      yalnız değişen hane dönmeli; iOS'ta "Hareketi azalt" açıkken dönmemeli.
- 2026-10-09 B paketi + rozet yayılımı aynı bayrağa eklendi (yeni bayrak
  YOK). Açıkken ek olarak:
  - [ ] Takip listesi, genel arama ve "takibe al" arama satırlarında da
        sembol rozeti (tür noktasının yerine).
  - [ ] Varlık sayfası (aramadan/takipten açılan): grafikte parmağı basılı
        gezdirince büyük fiyat o noktanın fiyatını, altındaki satır tarihini
        yazar; bırakınca güncel fiyata döner. Dönemin zirvesine ve dibine
        gelince hafif titreşim.
  - [ ] Fiyatın arkasında dönem yönünün renginde çok hafif hare (düz dönemde
        yok).
  - [ ] Portföy küçük halkası: dilime dokununca o tür seçilir (liste süzülür),
        seçili dilime ya da ortaya dokununca büyük halka açılır. Tur metni
        buna göre değişir.
- 2026-10-09 C paketi (sandık karakteri) aynı bayrağa eklendi (yeni bayrak
  YOK). Açıkken: boş ekranlarda (Portföy, takip listesi, işlemler, fiyat
  alarmları, haftanın özeti, aylık rapor, analiz notu) ikon yerine kapalı
  sandık; kilometre taşı sayfasında rozet yerine açılan sandık. Bayraksız
  düzeltme: haftanın özeti, aylık rapor ve analiz notu hata alınca artık
  "boş" yazmıyor, nedeni ve "Tekrar dene" düğmesini gösteriyor.
  - [ ] TestFlight'ta: hiç varlığı olmayan test hesabında Portföy ve takip
        listesi boş ekranına bak; kilometre taşı ilk eşikte görünür.
- 2026-10-09 D paketi (aylık hikâye) aynı bayrağa eklendi (yeni bayrak YOK).
  Açıkken aylık rapor her ayın ilk açılışında kart kart açılır: açılan
  sandık, notu çıkan varlık sayısı, belirgin hareketli en çok üç varlık;
  "Atla" ya da "Raporu aç" ile liste. Sonra listenin başında "Hikâye olarak
  izle". Paylaşım kartı bilinçli olarak YOK (rapor tuttuğun varlıkların
  adlarını taşır). Widget ve Live Activity'ye bu pakette dokunulmadı:
  widget tasarımı ayrı bir açık kararda bekliyor ve Swift/Kotlin burada
  derlenemiyor.
  - [ ] TestFlight'ta: Performans › Raporlar › Aylık rapor; hikâye bir kez
        oynamalı, ikinci açılışta doğrudan liste.
- 2026-10-09 kalanlar (PR #134) aynı bayrağa eklendi (yeni bayrak YOK).
  Açıkken Portföy'den açılan varlık detayında da grafikte parmağı gezdirince
  büyük fiyat ve tarih o noktayı yazar, zirve/dipte hafif titreşim
  (Karşılaştır modunda ve mevduatta yok). Bayraksız: "Başka yere koysaydın"
  kartı hata alınca "Tekrar dene" gösteriyor; yıllık özet aylık hikâyeyle
  aynı kabukta (görünüm aynı). Şirket/fon logoları: monogram rozette
  kalındı (karar 2026-10-09), logo işi yok.
  - [ ] TestFlight'ta: Portföy › bir hisse › grafikte basılı gezdir.
- 2026-10-09 widget ve Canlı Etkinlik (1, 3, 4, 6) aynı bayrağa eklendi
  (yeni bayrak YOK; 4 için `push-live-activity` fonksiyonu güncellendi,
  migration YOK). Açıkken: kilit ekranı kartında ve
  Ada'nın açık hâlinde çizgide gün başı kesik çizgisi ve (gün eksiye
  indiyse) günün dibi halkası, altında "┄ gün başı ◯ günün dibi"; ana ekran
  widget'ında (iOS + Android) ₺ ve kuruş küçük. Bayrak Canlı Etkinliğe
  oturum AÇILIRKEN geçer: açıkken yeni görünüm bir sonraki oturumda (ertesi
  seans) başlar. 4: kilit ekranı kartında "Günü sürükleyen THYAO ▲ %3,81
  +₺1.910" satırı (lejantın yerine), YALNIZ Ayarlar'da "Tutarları göster"
  açıkken (karar 2026-10-09 "Yalnız izin verene"); uygulama kapalıyken
  sunucu dakikada bir ileri taşır, sürükleyenin kimliği uygulama açılınca
  tazelenir. Claude fonksiyonu birleşmeden sonra iki sunucuya dağıttı.
  - [ ] TestFlight'ta: ertesi seans kilit ekranı kartı ve Ada'ya uzun basış;
        ana ekran widget'ında toplam (uygulamayı bir kez açınca yenilenir);
        "Tutarları göster" açıkken kartın altında sürükleyen satırı.

## ⏳ 2026-10-08 Kayıt hunisi istemcisi + panel ekranı (PR #69, bayrak `kayit_hunisi`)

PR #69 (2 Ekim) main'e hiç girmemişti: 0097 önce dağıtılmalıydı, 3 Ekim'de
yalnız SQL'i main'e alındı (iki sunucuda canlı), istemci dalda kaldı. Şimdi
güncel main'le birleşti. Sunucu değişikliği YOK.

- [ ] Remote Config'e `kayit_hunisi` (Boolean, varsayılan `false`, TestFlight
      koşulu `true`). Kapalıyken uygulama ağa çıkmaz; adımlar cihazda
      kuyrukta bekler, açılınca gönderilir. Yalnız bu sürümle KURULAN
      cihazlar huniye girer (güncelleme ile gelen girmez).
- [ ] Panel kısayolu (yerel): `tool/admin_dashboard/README.md` → "Kısayolu
      yeniden oluşturmak". Yasal metin zaten huniyi anlatıyor (1.2+), dokunulmadı.
## ⏳ 2026-10-09 Premium özellikler tek anahtara bağlandı: `paywall_enabled`

Kararın (2026-10-09): "Tek flag; adminde hepsi açık, diğerlerinde paywall
gerektiren işlemler kapalı". Balina Radarı (para akışı, hacim radarı, kripto
baskı, haftalık not, radar ayarları) ve ekstre AI eşleme artık yalnız
`paywall_enabled` açıkken herkese görünür; kapalıyken yalnız admin hesabında
(`push_admins`) görünür. Eskiden beri ücretsiz olanlar (sınırsız varlık,
sinyal sıklığı, göstergeler, 5 seri, ortaklar) değişmedi.
- [ ] Console'daki `balina_radari_acik` ve `ekstre_ai_esleme` artık OKUNMAZ;
      istersen silebilirsin, kalmaları zarar vermez.
- [ ] Ödeme hazır olana kadar `paywall_enabled` canlıda kapalı kalsın.
      TestFlight koşulunda açıksa admin olmayan test hesapları radar ve
      ekstre AI'ı kilitli görür (beklenen).
- [ ] Sunucu: `HAFTALIK_AKIS_SATIRI` secret'ını paywall açılana kadar
      yazma (Pazartesi özetindeki akış cümlesi uygulamadaki kapıyı bilmez).

## ⏳ 2026-10-08 Yeni paywall: sandık + kart destesi (dal `claude/project-thread-uryvqf`)

Yeni tasarım bayrak arkasında; bayrak kapalıyken eski paywall birebir.
Sunucu değişikliği ve migration yok.
- [ ] Remote Config'e `paywall_deste` (Boolean, varsayılan `false`) ekle;
      "TestFlight" koşulunda `true`. Paywall'u görmek için `paywall_enabled`
      da açık olmalı ve admin olmayan bir test hesabı gerekir (admin her
      kapıyı açık görür).
- [ ] TestFlight'ta dene: kartları iki yöne kaydır, okları hızlı art arda bas,
      farklı kilitlerden aç (varlık sınırı, Karşılaştır'da 3. seri, ortak
      ekle, sinyal sıklığı): deste o kilidin kartıyla başlamalı.
- [ ] Yıllık deneme süresi (yok / 7 / 14 gün; öneri 7) koddan değil mağaza
      ürününden gelir: App Store Connect "Introductory Offer" ve Play
      "free trial" aşaması. Deneme tanımlanmazsa ekran deneme göstermez.

## ⏳ 2026-10-08 Sadeleştirme 2 — yedi değişiklik bayrak altında (dal `claude/project-thread-v5c9qb`)

Plan: "sandık Sade Ekran Planı" (https://claude.ai/artifact/GDtX7QQzjB1nxBg5QRr8hW),
önce/sonra: https://claude.ai/artifact/JTisJaCXH8pH8NiPcnph6m. Sunucu, şema,
migration YOK; dağıtım gerekmez. Yedi bayrak da kodda KAPALI doğar; kapalıyken
ekranlar birebir eski. Tek bayraksız değişiklik: varlık sayfasındaki teknik
sinyal paneli artık yatırımcı seviyesine bakıyor (Başlangıç'ta gizli, varlık
detayıyla aynı kural — hata düzeltmesi).

- [ ] PR birleşip TestFlight build'i gelince Firebase › Remote Config'e yedi
      anahtarı **boolean, varsayılan false** ekle ve "TestFlight" koşuluyla
      `true` yap; telefonda dene:
      - `donem_hafizasi` — seçtiğin dönem Performans, varlık detayı/sayfası,
        Takip listesi ve Karşılaştır'da ortak.
      - `performans_tek_akis` — Performans tek sayfa; Grafik|Özet yok, dönem +
        Filtre tek satır (yalnız `period_summary_enabled` açıkken).
      - `portfoy_dagilim_cubugu` — Portföy'de büyük halka yerine küçük
        halka + lejant (senin seçimin "C"); açılışta dönerek dolar, halkaya
        dokununca büyük halka açılır.
      - `varlik_detay_katmanli` — varlık detayı: Pozisyonun (3 rakam +
        Ayrıntı) → Analiz (katlı) → Geçmiş ve belgeler.
      - `sinyal_on_ayar` — Sinyal ayarlarında Az / Dengeli / Çok; ayrıntı
        "Kategoriye göre özelleştir" altında. Dengeli = bugünkü varsayılanlar.
      - `raporlar_kapisi` — Performans'ta kupa yerine "Raporlar" (hafta özeti,
        aylık rapor, yıl özeti, Sıralama).
      - `genel_arama` — Ana ekranda Yenile yerine Ara (varlıklarım, piyasa,
        eylemler); yenileme aşağı çekerek.
      (2026-10-20: `donem_hafizasi`, `portfoy_dagilim_cubugu`, `genel_arama`
      koddan kalktı, koşulsuz.)
- [ ] Denedikten sonra hangilerinin herkese açılacağını söyle; açılanlar için
      sürüm notu + tanıtım turu adımı (CLAUDE.md "Yenilikler") ayrıca yazılır.

## ⏳ 2026-10-08 Yasal metin 1.8: fiyat kaynakları genel, "Onay sürümü", Premium maddesi (0127)

Gizlilik/KVKK 1.8, Koşullar 1.6, Açık Rıza 1.5. Bayraktan bağımsız: yeni
build'i alan herkes BİR KEZ onaylar (Açık Rıza adımı: RevenueCat eklendi;
kutu: Koşullar §2A Premium + Gizlilik/KVKK). Eski build daha yeni metni
görünce kapıyı açmaz. **Bundan sonra** fiyat kaynağı eklemek metne
dokunmaz; kişisel veri işleyişini değiştirmeyen düzeltmede yalnız "Sürüm"
artar, kimseye yeniden sorulmaz ("Onay sürümü" satırı).

- [ ] PR'ı birleştir (CI yeşil olunca).
- [x] **Supabase deploy** (`main`, hedef `ikisi`, migrations) — 0126 ile
      0127 birlikte, sırayla gider.
- [x] Hesap silmede RevenueCat kaydı (2026-10-10): `delete-account` artık
      `REVENUECAT_API_KEY` varsa RevenueCat abone kaydını da siler; metin
      Gizlilik/KVKK 1.9 (0138, esaslı değil, yeniden onay yok).
## ⏳ 2026-10-08 Ücretsiz sınırlar: 10 varlık, 5 takip, sinyal tek varlıkta (0126)

Senin kararın: ücretsizde 10 varlık (11.'si Premium ister), takip listesi 5
(2026-10-09 rakip kıyasıyla 7/3'ten yükseltildi),
sinyal bildirimi tek varlıkta (2. varlık Premium). Hepsi yalnız
`paywall_enabled` açıkken; paywall kapalı canlı kullanıcıda hiçbir şey
değişmez (takip listesi 7'de kalır). Var olan varlık/takip silinmez, yalnız
yeni ekleme durur.

- [ ] Migration 0126 (`sinyal_varlik_secimi`, yalnız ekleme) main'e girince
      "Supabase deploy" ile iki sunucuya (Frankfurt → Tokyo).
- [x] ~~Açılış günü `SINYAL_UCRETSIZ_VARLIK=1` secret'ı~~ GEREKMİYOR:
      tek sinyal varlığı kapısı 2026-10-10'da koddan kalktı (sinyal
      bildirimi paywall açıkken bütünüyle Premium). Secret konduysa
      etkisizdir. Güncel sıra en üstteki "PAYWALL AÇILIŞ GÜNÜ" listesi.
- [ ] Remote Config'te `free_asset_limit` ya da `free_watchlist_limit`
      anahtarlarını daha önce elle girdiysen değerleri kodu ezer:
      `free_asset_limit` = 10 yap; `free_watchlist_limit` paywall KAPALIYKEN
      okunan sınırdır, 7 kalsın. Paywall açıkkenki takip sınırı yeni anahtar
      `paywall_watchlist_limit` (varsayılan 10; Console'a girdiysen 10 yap).
      ~~`free_signal_assets`~~ 2026-10-10'da kalktı.

## ⏳ 2026-10-08 Eurobond, ABD borsası, varlık masrafları (0124, 0125) — dal `claude/eurobond-abd-borsasi-oe2amo`

Üç yeni bayrak, hepsi KAPALI doğar (Firebase Console'da anahtarı oluştur):
`abd_hisse`, `eurobond`, `varlik_masraflari`. Kapalıyken ekranlar birebir
eski. **Bayraktan bağımsız tek görünür etki:** Gizlilik ve KVKK 1.7 (iki
yeni fiyat kaynağı: Börse Frankfurt, Ziraat Bankası; yalnız sunucudan,
kişisel veri yok). Yeni build'i alan herkes metni BİR KEZ kutuyla onaylar
(rıza değil); eski build 1.7'yi görünce kapıyı açmaz.

Sıra önemli:
- [ ] PR'ı birleştir (CI yeşil olunca).
- [x] **Supabase deploy** (Actions, `main`, hedef `ikisi`): migrations
      (0124 eurobond tabloları + cron, 0125 belgeler 1.7) ve functions
      `eurobond-fiyat`, `eurobond-seri` ve ortak kodu değişenler: `analyze-signals`,
      `check-price-alerts`, `daily-brief`, `fetch-inflation`, `leaderboard-snapshot`,
      `push-live-activity`, `yurt-ici-kotasyon` (en kolayı: functions = tümü). Yeni secret YOK:
      eurobond cron'u `KRIPTO_CRON_SECRET`'ı kullanır.
- [x] `python tool/sema_esitlik.py` — iki sunucu eşit mi.
- [x] İlk fiyat turunu bekle (hafta içi 09:00–19:40 TR, 20 dk'da bir) ya da
      Tokyo'da elle: `select public.trigger_eurobond_fiyat();` Sonra
      kontrol: `select count(*), max(guncellendi) from eurobond_fiyat;`
      (37–38 tahvil beklenir).
- [ ] Bayrakları önce kendi cihazında (TestFlight koşulu) aç:
      `abd_hisse` → `varlik_masraflari` → `eurobond`. `eurobond`'u fiyat
      tablosu dolmadan açma: eklenen lot fiyatsız kalır.
- [x] ~~Console'da `tur_secici_izgara` anahtarını oluştur (KAPALI)~~:
      bayrak 2026-10-20'de koddan kalktı, ızgara koşulsuz.
- [ ] Karar (bende varsayılan): eurobond değeri **piyasa fiyatından**
      (Frankfurt temiz + işlemiş faiz); Ziraat alış fiyatı yalnız "bankaya
      satarsan" satırında. Banka alış fiyatıyla değerleme istersen söyle.

Bilinen sınırlar: yalnız USD eurobond eklenebilir (EUR tahvil için geçmiş
değer yolu kur bilmiyor; `TECHNICAL_DEBT.md`); ABD hissesinde temettü
otomatik yakalanmaz; Live Activity ve widget'ın "borsa açık" saati BIST'e
göre.

## ⏳ 2026-10-08 Sadeleştirme kalanları + bulut oturumu kurulumu — PR #110 (dal `claude/project-thread-ad3on0`)

Sunucu, şema ve bayrak değişikliği YOK; dağıtım gerekmez. Bugün kartının
görünümü aynı. **Analitik:** `today_row_shown` olayında `yesil`/`haftalik`/
`aylik`/`olay_*` türleri bu sürümden itibaren biter, `oynayan` başlar
(kart bunları 2026-10-04'ten beri çizmiyordu; sayım yanlıştı).

- [x] PR #110 birleşti (282b7c2).
- [ ] **PR #111** (aynı dal, 2. tur): 12 kart daha `SandikCard`, 5 seçici
      `SandikSegment` (8pt uzun, seçim amber dolgu yerine nötr kayan zemin),
      açık tema kontrastı, başlık uçuşu (2.14), çıkış yalnız Profil'de
      (ana ekran üst çubuğundan kalktı). Sunucu/migration yok.
      CI yeşil olunca birleştir; cihazda seçicilere ve açık temaya bak.
- [ ] **Kilit widget'ı saat damgası** (#111, Swift; CI derlemez, ilk
      derleme TestFlight koşusunda): seans açıkken widget rakamı
      uygulamanın kaydından okuyorsa altta "13:05 itibarıyla" (tutar
      görünürse "· 13:05") yazar. Canlı Etkinlik ile fark kalırsa
      sebebi görünür olur. TestFlight'ta kilit ekranında bak; derleme
      kırılırsa iOS koşusu söyler.
- [ ] **Bayrak `varlik_hero_gecisi`** (yeni, varsayılan kapalı): Portföy
      satırından varlık ekranına geçişte kod (THYAO) satırdan başlığa uçar.
      Önce kendi cihazında koşullu aç (TestFlight), push ve geri dönüşte
      metin bozuluyor mu bak; iyiyse herkese aç.
- [ ] **Bulut MCP'leri (birleştikten sonra, bir kez):** Project settings ›
      Cloud environment › ortamın yanındaki dişli › **Setup script**:
      `bash tool/bulut_kurulum.sh` — Flutter 3.47.2 + `codebase-memory-mcp`,
      `dart`, `ui-ux-pro-mcp` (Linux yolları, `-s local`). `.mcp.json`
      değişmez; yerel makinen etkilenmez. Yeni açılan bulut oturumlarında
      geçerli.
- [ ] **Skill'ler repoya (bilgisayarında, birleştikten sonra, bir kez):**
      `git pull && git add .claude/skills && git commit -m "skill'ler repoya" && git push`
      — `.gitignore` artık yalnız `.claude/skills/`'i içeri alır;
      `settings.local.json`, hook'lar, yerel bellek dışarıda kalır. Bunu
      yapana kadar bulut oturumunda CLAUDE.md tablosundaki skill'ler YOK.
- [x] Karar (2026-10-08): varlık detayı ile varlık sayfası **olduğu gibi
      kalır** — iki grafik ayrı (`TECHNICAL_DEBT.md` "İki varlık yüzeyi").
- [ ] Gerçek cihazda açık tema: yasal metin ekranı ve grafik ekranları.

## ⏳ 2026-10-08 Premium satın alma (RevenueCat) — dal `claude/project-thread-uryvqf`

Uygulama tarafı hazır, hepsi `paywall_enabled` arkasında (bayrak KAPALI kaldıkça
mağazadaki kullanıcı hiçbir şey görmez; migration ve sunucu değişikliği yok).
Bu PR'daki düzeltmeler: Sinyal Ayarları'ndaki ödemesiz "Aç" düğmesi release'ten
kalktı (yalnız debug'da uzun basış), satın alma artık gerçek (taklit 600 ms
yok), paywall yalnız gerçekten kilitli özellikleri satıyor, premium göstergeler
gerçek hakka bağlı. Deneme süresi ve fiyat MAĞAZADAN okunur.

Paywall'u açmadan önce sırayla:
- [ ] App Store Connect: abonelik grubu "sandık Premium", iki ürün — aylık
      79,99 ₺, yıllık 649,99 ₺ (karar 2026-10-10; ürün kimlikleri ör.
      `sandik_premium_aylik`, `sandik_premium_yillik`). Yıllıkta 7 gün
      deneme ("Introductory Offer → Free"); açılışta ilk yıl 499,99 ₺
      tanıtım teklifi ("Pay up front", Play'de "introductory price").
      Paid Applications sözleşmesi + banka/vergi bilgisi tamam olmalı.
- [ ] Play Console: aynı iki abonelik (base plan aylık/yıllık), istersen
      "free trial" teklifi. Ödeme profili tamam olmalı.
- [ ] RevenueCat: proje + iOS ve Android uygulaması; entitlement kimliği
      tam olarak `premium`; "default" offering içinde Monthly ve Annual paket.
      App Store Connect API anahtarı ve Play servis hesabı JSON'u RevenueCat'e.
- [ ] GitHub secret'ları (build'e girer): `REVENUECAT_IOS_KEY` (appl_…),
      `REVENUECAT_ANDROID_KEY` (goog_…). Yoksa satın alma "kullanılamıyor" der.
- [ ] Supabase secret'ları (iki sunucu): `REVENUECAT_WEBHOOK_SECRET`,
      `REVENUECAT_API_KEY`; RevenueCat › Integrations › Webhook adresi
      `https://ybdbzouzhzwthjgwlbmk.supabase.co/functions/v1/revenuecat-webhook`,
      Authorization başlığı = webhook secret.
- [x] Yasal metin: 2026-10-08 1.8 / Koşullar 1.6 / Açık Rıza 1.5 ile metne girdi (0127). Eski not: taslak `/mnt/project-files/paywall/abonelik_maddesi_taslak.md`
      (Koşullar §2A, Gizlilik §3.6/§5/§6/§7). Açılış yayınında md'ye girer,
      sürüm artar, migration. Hesap silmede RevenueCat kaydını silen çağrı
      2026-10-10'da eklendi (Gizlilik/KVKK 1.9, 0138); `REVENUECAT_API_KEY`
      secret'ı aynı zamanda bu silmeyi de açar.
- [ ] Sandbox testi: TestFlight'ta kendi cihazında `paywall_enabled` (koşullu)
      aç → satın al, geri yükle, iptal; `premium_haklari`'nda satır `sandbox=true`.
- [ ] ~~Açılış günü sırası 0115–0118 bölümünde~~ 2026-10-10: güncel sıra
      en üstteki "PAYWALL AÇILIŞ GÜNÜ" listesi; `SINYAL_UCRETSIZ_SLOT`
      artık isteğe bağlı (kapı açıkken yoksa 1).
- [ ] İsteğe bağlı Remote Config: `free_signal_slots_per_day` (varsayılan 1),
      `free_compare_series` (varsayılan 2 = kendi serine ek bir kıyas;
      Premium 5), `free_partner_limit` (varsayılan 1; var olan ortaklıklar
      korunur, yalnız yeni ortak eklemek durur). Hepsi yalnız
      `paywall_enabled` açıkken işler.

## ⏳ 2026-10-05 Ekstre: hareketlerden gerçek alış, tanılama, AI sütun eşleme (0121, 0122), admin Premium (0123) — dal `claude/ekstre-yukleme-3lvw41`

Bayraksız gelen iki düzeltme (mağazadaki davranışı yalnız iyileştirir):
TEFAS fon listesi boş gelince artık "fon listesi alınamadı" yazar (önceden
banka ekstresindeki fonların hepsi sessizce düşüyordu); "PORTFÖY" geçen fon
unvanı sembol sanılmaz (üç fonluk banka tablosu hiç anlaşılmıyordu).

Üç yeni bayrak, hepsi KAPALI doğar (Firebase Console'da anahtarı oluştur):
- `ekstre_hareketleri`: banka ekstresindeki hesap hareketlerinden dönem içi
  alışların GERÇEK tarih ve fiyatı (yoksa maliyet ekstre günü fiyatı).
  Sunucu işi yok; önce kendi cihazında aç, kendi Mayıs ekstrenle dene.
- `ekstre_tanilama`: okunamayan ekstrede "Tanılama metnini kopyala"
  (ad/numara/tutar maskeli tablo düzeni). Sunucu işi yok.
- `ekstre_ai_esleme`: "Yapay zekâyla eşle" — **Premium'a özel** (senin
  kararın). Kapı varlık notlarıyla aynı (`premium_icerik_gorebilir`): paywall
  kapalıyken herkes kullanır, `paywall_enabled` açılınca yalnız Premium;
  sunucu da ayrıca denetler (403). Sırası önemli:
  1. PR birleşince **Supabase deploy** (main, hedef `ikisi`, migrations +
     fonksiyon `ekstre-esle`) → 0121 + 0122 + 0123 iki sunucuya; şema eşitliği
     yeşil. Bunu Claude yapar. `ANTHROPIC_API_KEY` zaten iki sunucuda.
     İsteğe bağlı secret'lar: `EKSTRE_GUNLUK_HAK` (kullanıcı başına günlük
     istek, yoksa 10), `EKSTRE_AYLIK_TAVAN_USD` (yoksa 10 $; dolunca 429).
  2. Gizlilik ve KVKK 1.6 (Koşullar 1.5, Açık Rıza 1.4 kalır). 1.6'yı
     taşıyan build mağazaya 0122'den SONRA çıkar; eski build'ler 1.6'yı
     görünce kapıyı açmaz, yeni build bir kez sorar.
  3. Bayrağı önce kendi cihazında aç.
- **Admin hesabı Premium'u kilitsiz görür** (senin isteğin): admin =
  `push_admins` tablosundaki hesap (push tanılamasıyla aynı). Sunucu 0123
  (`premium_mi_kullanici` admin'e true), uygulama `effectivePremiumProvider`
  (`is_push_admin`). Bayrak yok: admin olmayan herkes için sonuç birebir eski.
- RevenueCat metne girince sürüm artık **1.7** olacak (1.6 bu iş için kullanıldı).

## ⏳ 2026-10-05 Yasal metin 1.5: varlık notları, geri bildirim, Premium hakkı (0120)

Koşullar, Gizlilik ve KVKK 1.5 oldu (Açık Rıza Metni 1.4'te kaldı: yapay
zekâya kişisel veri gitmiyor). Yayın sırası:
1. PR birleşince **Supabase deploy** (main, hedef `ikisi`, migrations) → 0120
   iki sunucuya; şema eşitliği yeşil olmalı. Bunu Claude yapar.
2. Ancak ondan sonra 1.5'i taşıyan build mağazaya. Eski build'ler (1.4)
   sunucuda 1.5'i görünce kapıyı açmaz; yeni build bir kez sorar
   (kutu + bilgilendirme; rıza yeniden okutulmaz).
3. Web (`docs/`) main'e girince GitHub Pages'te kendiliğinden yayınlanır.
4. RevenueCat SDK gelince metne RevenueCat eklenecek (1.6, aynı süreç).

## ⏳ 2026-10-05 Balina radarı tamamlama + yapay zekâ notu + Premium altyapısı (0115–0118) — dal `claude/project-thread-w9jtzj`

Her şey bayrak arkasında: `balina_radari_acik` ve `paywall_enabled`
KAPALI kaldıkça mağazadaki kullanıcı hiçbir değişiklik görmez. Migration'lar
yalnız ekler (yeni tablo/kolon/RPC); eski sürümlerin okuduğu hiçbir şey
değişmedi. 0118 `profiles.haftalik_hareket_satiri` varsayılanı `true`: bugün
Pazartesi bildirimine giren hareket satırı aynen gelmeye devam eder.

Yayın sırası (sıra önemli):
- [ ] PR'ı birleştir → Supabase deploy, dal `main`, hedef `ikisi`,
      migration + fonksiyonlar (`analiz-hazirla`, `analiz-topla`,
      `revenuecat-webhook`, `weekly-summary`, `kripto-hacim-gozlem`).
- [ ] Secret'lar (iki sunucuya da): `ANTHROPIC_API_KEY` notları açar.
      Anahtar yokken haftalık/aylık cron 503 `anahtar_yok` döner, para
      harcanmaz. Anahtarı ancak notların üretilmesini istediğinde koy.
      Aylık harcama tavanı `ANALIZ_AYLIK_TAVAN_USD` (yoksa 50 $; aşılınca
      daha ucuz modele iner).
- [ ] İlk notları kendi cihazında gör: Pazar 17:00 UTC cron'u ya da
      Tokyo SQL Editor'da `select public.trigger_analiz_hazirla('haftalik');`
      → ~1 saat sonra `analiz-topla` toplar. Reddedilen not yayınlanmaz;
      neden `varlik_analizi.red_nedeni`'nde.
- [ ] `balina_radari_acik` = true (önce kendi cihazında). Açılınca:
      Ana sayfa "Bugün" şeridi (yalnız olağandışı hareket varsa), fon/hisse/
      kripto kartları + ayrıntı ekranları, Haftanın özeti listesi, not
      kutusu, Ayarlar › Bildirimler'de iki anahtar, tur adımı "radar" ve
      sürüm notu maddesi görünür.
- [ ] Yasal metin (bayrak açılmadan ÖNCE, aynı yayında): not geri bildirimi
      (👍👎 + "yanlış sayı" metni, `not_geri_bildirim`) yeni bir saklama;
      RevenueCat yeni üçüncü taraf. `legal/tr/*.md` + sürüm + `_build_legal.py`
      + migration + yeniden onay. Anthropic'e kişisel veri GİTMEZ (yalnız
      piyasa ölçümleri), yine de alt işleyen listesine yazılması önerilir.
      Bayrak kapalıyken metne yazmadım: yeniden onay kapısı bugün bütün
      kullanıcılara görünmeyen bir özellik için açılırdı.
- [ ] Premium (ayrı karar): uygulamadaki satın alma hâlâ temsili
      (`paywall_screen.dart`); RevenueCat SDK'sı senin kararını bekliyor.
      Sunucu hazır: `revenuecat-webhook` için `REVENUECAT_WEBHOOK_SECRET` ve
      `REVENUECAT_API_KEY`. Açılış günü sırası:
      `select public.erken_kullanici_hediyesi_ver('<kesim>', 90, 14);` →
      `paywall_enabled` (Remote Config, yayılsın) →
      `update public.premium_ayar set kapi_acik = true;`. Sıra önemli:
      kapı önce açılırsa bayrağı henüz almamış ücretsiz kullanıcı notu
      "açılamadı" gibi görür (ekran artık bu durumda kilidi gösteriyor ama
      kartlar boş kalır).
      Fiyat (kararın 2026-10-10, 49/399'un yerine): aylık 79,99 ₺, yıllık
      649,99 ₺. Mağaza ürünleri bu fiyatla açılır; Remote Config
      `premium_price_monthly` = `79,99₺/ay`, `premium_price_yearly` =
      `649,99₺/yıl` (kod varsayılanı da bu; Console'da eski 49/399 girdiysen
      güncelle). Apple Small Business Program'a kayıt ol (yoksa ilk yıl %30
      kesinti). Analiz: https://claude.ai/artifact/MnDNN3LJW3kU1jyUkWtPKv.
      Notlar üretilmeden paywall'u açma: karşılaştırma tablosu notu vaat
      ediyor.

## ⏳ 2026-10-05 Maaş günü birikim hatırlatması (Faz 2, 0119)

Ayarlar › Bildirimler'de "Maaş günü hatırlatması" (yalnız `birikim_serisi`
bayrağı açıkken görünür): ayın bir günü seçilir, o gün 10:30'da, o ay hiç
alım yoksa tek push gider; alım varsa gitmez. Varsayılan kapalı (opt-in) —
migration canlıda kimseye push göndermez. Yasal metin değişmedi: "takvim
hatırlatmaları" + "bildirim tercihleri" kapsıyor; defter en çok ~2 ay tutulur.
- [ ] Sıra: PR birleş → Supabase deploy (dal `main`, hedef `ikisi`,
      migration + `calendar-nudge` fonksiyonu). Uygulama kolonu yalnız
      bayrak açıkken okur; deploy'dan önce bayrağı açma.
- [ ] Deneme: kendi cihazında bayrak açık, Ayarlar'da bugünün gününü seç,
      o ay alımın yoksa Tokyo'da `select public.trigger_calendar_nudge_birikim();`
      (alımın varsa push gitmez, beklenen bu).

## ⏳ 2026-10-05 Aylık birikim serisi (Faz 1) — bayrak `birikim_serisi` KAPALI

Kararların (5 Ekim): ritim aylık, son 12 ayda 1 mola, BES otomatik katkısı
sayılır, maaş günü hatırlatması yapılacak (Faz 2, ayrı PR). Rapor:
https://claude.ai/artifact/SVA5cQaxt5431EMkFmxsdw

Bu PR yalnız uygulama tarafı; **sunucu değişikliği ve deploy yok**. Bayrak
kapalıyken Özet ve kutlamalar birebir eski. Açınca: Performans › Özet ›
"Birikim disiplinin" kartının altında "N ay art arda", 12 aylık nokta şeridi,
en uzun seri, mola hakkı; 3/6/12/24/36 aylık seriler, yalnız o ayın alımı
seriyi tam eşiğe getirdiğinde kutlanır (ayda en çok bir kutlama kuralı aynı).
- [ ] PR birleşince Firebase Remote Config'te `birikim_serisi` = true,
      önce yalnız kendi cihazın (koşul: kullanıcı/cihaz), Özet'e bak.
- [ ] Herkese açmadan önce: sürüm notu (`surum_notlari.dart`) + Performans
      tur adımı metnine "birikim serin" eklenmeli (bayrak kapalıyken eklenmedi;
      tur kapalı özelliği anlatmasın diye).
- Bilinen sınır: Birlikte görünümünde Özet kartındaki seri ortak defterden
  sayılır (kartın diğer sayıları gibi); kutlama yalnız kendi lotlarından.

## ⏳ 2026-10-05 Supabase Free plan kotası — cron geçmişi saklama (0112) + kripto 2 dk (0113) + db_logs başarılı satır 1 gün (0114)

Durum (Tokyo, bu dönem): DB 342/500 MB, Log Ingestion 1.22/1 GB, Log Query
206/100 GB. Log limitleri **2027 başına kadar uygulanmıyor** (yumuşak
başlangıç); uygulandığında Log Query aşımı yalnızca log ekranını kısar
(sonraki ay 1 saat saklama + dakikada 10 sorgu), uygulamayı durdurmaz.
Asıl risk DB boyutu: 500 MB'ı geçen Free proje salt okunur kipe düşer.

Log Query'yi repo üretmiyor (workflow'lar yalnız `database/query` çağırır).
Taranan log = panelde açık Logs/Edge Functions/Reports sekmeleri, CLI veya
yerel Claude'un Supabase MCP `get_logs` çağrıları. Açık bırakılan canlı
log sekmesi saniyelerle yeniden sorgular.

- [ ] PR'ı birleştir → Supabase deploy, dal `main`, hedef `ikisi`,
      yalnız migration (fonksiyonda yalnız yorum değişti).
- [ ] Ertesi sabah (03:35 UTC'den sonra), Tokyo SQL Editor, bir kez
      (silinen yer ancak böyle diske döner; tablo birkaç sn kilitlenir):
      `vacuum full public.db_logs;` ve `vacuum full cron.job_run_details;`
- Ölçüm 2026-10-05 (Tokyo): db_logs 198 MB / ~305 bin satır, fon_akis_gunluk
  42 MB, net._http_response 35 MB, cron.job_run_details 6 MB.
- [ ] Salt okunur ölçüm (Tokyo SQL Editor), sonucu thread'e yapıştır:
      ```sql
      select n.nspname||'.'||c.relname as tablo,
             pg_size_pretty(pg_total_relation_size(c.oid)) as boyut,
             c.reltuples::bigint as satir_tahmini
        from pg_class c join pg_namespace n on n.oid = c.relnamespace
       where c.relkind = 'r'
       order by pg_total_relation_size(c.oid) desc limit 15;
      ```
- [ ] Panelde açık Logs / Edge Functions log sekmelerini kapat; log
      okumayı kısa zaman aralığıyla (son 1 saat) yap.

## ⏳ 2026-10-05 Onay ekranı düzeni (#95) + duman testi (#96)

#95 main'de (TestFlight/Play build'i tetiklendi; sunucu değişikliği yok,
deploy gerekmez): yasal koşullar kutucuğu büyük ve amber çerçeveli (kayıt +
kapı), bir adım onaylanınca liste sıradaki adıma kendiliğinden kayar, kapının
"Neler değişti" notu katlanır ve kapalı gelir. #96: emülatör duman testi
#92'den beri kırmızıydı (karşılama tanıtımı + koşulsuz yasal kapı); test
artık "Atla" ve kapı adımlarından geçer.
- [ ] TestFlight'ta: kapı (eski onaylı hesap) ve kayıt ekranında kutucuk
      görünür mü, Açık Rıza onaylanınca ekran kutuya kayıyor mu.

## ⏳ 2026-10-05 Dövizli satışta satış günü kuru (0111) — bayrak `satis_gunu_kuru` KAPALI

Sorun: dolar/euro cinsi varlık satılınca ele geçen tutar TL'ye **alım
kuruyla** çevriliyordu; kur kazancı gerçekleşen kâra ve nakit akışına
girmiyordu (30 TL'den alınıp 41 TL'den satılan 100 $ → 0 TL kâr). Düzeltme:
yeni satış satırı satış günü kurunu `assets.sell_fx_rate`'e yazar; maliyet
alım kuruyla kalır. Geçmiş satışlar değişmez (o günün kuru kayıtlı değil).

> **BİRLEŞTİ VE DAĞITILDI 2026-10-05:** PR #98 main'de (693ad2b); 0111 iki
> sunucuda (Actions run 37307983966, hedef `ikisi`, yalnız migration), şema
> parmak izi Tokyo = Frankfurt. Kalan tek adım 4: bayrağı açmak (sende).

**Dağıtım sırası (ters sırada bayrak açıkken dövizli satış PGRST204 ile
reddedilir):**
- [x] 1. PR'ı birleştir (bayrak kapalı: davranış birebir eski).
- [x] 2. Migration `0111_satis_gunu_kuru.sql` → **iki sunucuya**
      (`supabase-deploy.yml`, hedef `ikisi`). Yalnız boş geçilebilir sütun.
      Doğrula (salt okunur):
      `select column_name from information_schema.columns where table_name = 'assets' and column_name = 'sell_fx_rate';`
- [x] 3. `python tool/sema_esitlik.py` → ŞEMA EŞİT (deploy'un eşitlik kapısı geçti).
- [ ] 4. ANCAK SONRA Firebase › Remote Config: `satis_gunu_kuru` = `true`
      (önce kendi cihazına). Dövizli bir varlıktan küçük bir satış yap;
      Özet'teki "gerçekleşen" satırı kur farkını göstermeli.

## ⏳ 2026-10-05 Eylül TÜFE'si gelmedi — takvim düzeltmesi (0110) — dal `claude/aylik-enflasyon-eylul-358xmm`

Belirti: Eylül TÜFE'si açıklandı, uygulamada aylık enflasyon hâlâ Ağustos.
Kök neden: `fetch-inflation` yalnız ayın 3'ü/4'ü koşuyordu; Ekim'de ikisi
de hafta sonu (TÜİK/EVDS iş gününde yayımlar) → tablo Ağustos'ta kaldı,
sonraki deneme Kasım'dı. Aylık özet push'u da aynı sebeple gitmedi.
0110: çekim ve aylık özet ayın 3'ü–12'si her gün (çekim 10:05 + 16:05,
özet 10:30). Yalnız takvim; istemci değişmez, eski sürümler etkilenmez.

- [ ] Teşhisi doğrula (salt okunur, Tokyo SQL Editor):
      `select max(period) from inflation_index;` → `2026-08-01` beklenir.
- [ ] PR'ı birleştir → Supabase deploy, dal `main`, hedef `ikisi`,
      yalnız migration (fonksiyon değişmedi). Numara 0110 doluysa yeniden adlandır.
- [ ] Bu ayı beklemeden kapatmak istersen (normal cron yolu, push göndermez):
      `select public.trigger_fetch_inflation();` → birkaç sn sonra
      `select max(period) from inflation_index;` → `2026-09-01`.
      Aylık özet push'u ertesi sabah 10:30'da kendiliğinden gider.

## ⏳ 2026-10-05 Okuma sadeleştirme — belgeler 1.4 + kutu 1.1 (0109) — dal `feat/okuma-sadelestir` (yerel, push yok)

Kullanıcı kararı (2026-10-05): *"Tüm hepsini içinden onaylatmak çok uzun bir
process gibi oldu."* Kayıtta ve kapıda artık YALNIZ **Açık Rıza Metni**
(sonuna kadar okunur, rıza metnin sonunda) ve **Yatırım Uyarısı** okunur.
Koşullar / Gizlilik / KVKK salt okunur bağlantı; tek kutu (1.1): "Kullanım
Koşulları'nı kabul ediyorum ve 18 yaşından büyüğüm. Gizlilik Politikası ve
KVKK Aydınlatma Metni ile bilgilendirildim." — açık rıza İÇERMEZ.

**⚠️ Migration numarası GEÇİCİ (0109).** Dağıtımdan önce iki sunucunun
defterini sorgula (`supabase_migrations.schema_migrations`, son numara);
0109 doluysa dosyayı sıradaki boş numaraya yeniden adlandır (balina dersi).
İçerik yalnız ekler ve kendini doğrular; numara gövdeyi etkilemez.

**Dağıtım sırası (ters sırada yeni istemcinin onayı "yasal metin yok:
kosullar/1.4/tr" ile reddedilir, kapı her açılışta yeniden sorar):**
- [ ] 1. Migration → **iki sunucuya** (`supabase-deploy.yml`, hedef `ikisi`;
      Frankfurt → Tokyo). Fonksiyon/şema değişmez, yalnız 6 metin satırı.
      Doğrula (salt okunur):
      `select tur, surum, dil from yasal_metinler where surum = '1.4' or (tur = 'kayit_tek_kutu' and surum = '1.1') order by 1, 3;`
      → 4 belge 1.4 + kutu 1.1 (tr, en); 1.3 ve kutu 1.0 yerinde.
- [x] 2. `python tool/sema_esitlik.py` → ŞEMA EŞİT.
- [ ] 3. ANCAK SONRA uygulama (PR → main). Pages web'i de 1.4 ile yayınlar.
- **1.3'ü onaylamış herkes 1.4'ü BİR KEZ görür:** bir sonraki açılışta kapıda
  "Güncellenen belgeler" + "Neler değişti" (1.4); Açık Rıza Metni'ni sonuna
  kadar okuyup onaylar, kutuyu işaretler, tek dokunuşla biter (tek RPC).
  Eski kutu 1.0 tamam sayılmaz — kutu o tek seferde alınır, ikinci ekran yok.
  1.3 taşıyan eski sürümler sunucuda 1.4'ü görünce kapıyı hiç açmaz (çift
  onay yok — `uygulamaEski`, test `test/yasal_onay_service_test.dart`
  "0109").

## ⏳ 2026-10-05 Bayrak temizliği — dal `feat/bayrak-temizligi` (yerel, PR senin onayında)

Karar (2026-10-05): *"Önerilerin hepsini uygula."* 2026-10-04'te varsayılanı
AÇIK yapılan **15 Remote Config bayrağı koddan kaldırıldı**; açık davranış
kalıcı, eski (kapalı) yollar silindi: `ilk_varlik_kolay`,
`karsilama_tanitimi`, `seviye_anketi`, `bugun_karti_kiyas`,
`varlik_islem_cubugu`, `tek_ortak_secici`, `tek_kiyas_yuzeyi`,
`siralama_tek_sayfa`, `performans_ayar_sade`, `yaris_duello_arena`,
`tek_onay_kutusu`, `ortak_secimi_tasi`, `yasal_onay_kaydi`,
`yasal_kapi_en_yeni`, `zorunlu_okuma`.

- [x] **PR'ı incele ve birleştir (#92, birleşti) — bedeli:** bu PR birleşip yayımlanınca bu
      15 özellik artık **Firebase Console'dan kapatılamaz**; geri almak yeni
      sürüm ister. Aşağıdaki bölümlerdeki "Console'a `false` ekleyerek kapat"
      talimatları o sürümden itibaren GEÇERSİZ (yalnız eski sürümlerde
      çalışır). Birleşene kadar eski talimatlar geçerli.
- [ ] Birleştikten ve yeni sürüm yaygınlaştıktan sonra (isteğe bağlı):
      Console'da bu 15 anahtardan tanımlı olanları sil — yeni sürüm okumaz,
      eski sürümler varsayılanı (açık) kullanır. Acele yok, zararsız.
- [ ] **`yeniden_onay_kapisi` = `false` KALICI KALIR — silme, değiştirme.**
      O anahtarı eski sürümler (#85) okuyor; bu PR ona dokunmaz.
- [ ] Emülatörde bak: karşılama tanıtımı (uygulamayı sil-yükle), kayıt (tek
      kutu + beş metin zorunlu okuma), Bugün kartı H düzeni, Profil/Performans
      › Sıralama + tek ortakta düello arenası, Performans kapsam çipi +
      "Bugünkü portföyle" rozeti (Ayarlar › Görünüm), Ayarlar grupları +
      Gelişmiş, boş ana ekranda vitrin, varlık ekranında Al · Sat · Temettü.

## ⏳ 2026-10-04 Fon para akışı (Balina B1) — dal `feat/balina-fon-akisi` (yerel, push yok)

Fon/BES sayfasında "Para akışı" kartı: son haftanın net girişi/çıkışı, 8
haftalık çubuklar, fon büyüklüğü, yatırımcı sayısı ve kurala uyan büyük
giriş/çıkış günleri. Veri TEFAS'tan sunucuda toplanır (`akis-gozlem`, 0106).
Bayrak `balina_radari_acik` **KAPALI** doğar; aşağıdaki sıra bitmeden açma.

> **DAĞITILDI 2026-10-05** (Actions run 37238691709, hedef `ikisi`): migration
> 0106 + 0107 + 0108 ve `akis-gozlem`, `hacim-gozlem`, `kripto-hacim-gozlem`,
> `weekly-summary` iki sunucuda; ŞEMA EŞİT. Aşağıdaki "deploy" maddeleri
> tamam; ilk doldurmayı cron kendiliğinden yapar (fon penceresi ~2 günde
> dolar), beklemek istemezsen tetikleyicileri elle çağır. Numaralar iki kez
> kaydı: canlıda 0105 zaten PR #90'a aitti; bu dal #90'ın üstüne oturur,
> **önce #90'ı birleştir**.

- [ ] Dalı incele, uygunsa PR aç / birleştir (birleştirme sende).
- [ ] **Supabase deploy, hedef `ikisi`:** migration `0106_fon_akisi.sql` +
      fonksiyon `akis-gozlem`. Yeni secret YOK (`TEFAS_NAV_CRON_SECRET`
      paylaşılır). Sonra `python tool/sema_esitlik.py` → ŞEMA EŞİT.
- [ ] İlk doldurma (cron'u beklemeden, etkin sunucuda SQL Editor):
      `select public.trigger_akis_gozlem();` — 90 sn arayla ~7 kez. Kontrol:
      `select count(*), min(tarih), max(tarih) from fon_akis_tur where fon_sayisi > 0;`
      → ~89 gün, `max` son işlem günü.
- [ ] Yanlış alarm denetimi (R-73): elindeki 10 fonda "Büyük hareketler"
      listesi makul mü? Kural (2026-10-04): 4 sapma + %3 + fon ≥ ₺250 mn,
      para piyasası fonları hariç. Yerel ölçüm (29 işlem günü, 1.375 fon):
      günde ~16 olay, fonların %21'inde en az bir olay; bunların 275'i
      bildirim kademesinde (≥ %5, ≥ ₺25 mn, penceredeki en büyük akış;
      203 fon). Oranların paydası akıştan önceki fon büyüklüğü. Eşikler `_shared/balina.ts`'te tek yerde.
- [ ] **Hisse hacim radarı (B2):** aynı dağıtımda migration
      `0107_hisse_hacim.sql` + fonksiyon `hacim-gozlem` (hedef `ikisi`; yeni
      secret YOK, `PRICE_ALERTS_CRON_SECRET` paylaşılır). İlk doldurma tek
      çağrı: `select public.trigger_hacim_gozlem();` (3 aylık seri tek
      istekte gelir). Kontrol:
      `select count(distinct ticker), max(tarih) from hisse_hacim_gunluk;`
- [ ] **Kripto alıcı baskısı (B3):** migration `0108_kripto_hacim.sql` +
      fonksiyon `kripto-hacim-gozlem` (yeni secret YOK). İlk doldurma tek
      çağrı: `select public.trigger_kripto_hacim_gozlem();` Kontrol:
      `select count(distinct ticker), max(tarih) from kripto_hacim_gunluk;`
- [ ] **Haftanın özeti akış cümlesi** (kararın 2026-10-04: olay başına ayrı
      bildirim yok, Pazartesi özeti akışa değinir). `weekly-summary`
      fonksiyonunu da dağıt (hedef `ikisi`). Cümle KAPALI doğar; bayrağı
      açtığın gün iki projede function secret olarak yaz:
      `HAFTALIK_AKIS_SATIRI=1`. Kuru koşu:
      `select public.trigger_weekly_summary();` yanıtında `flow_sentences`
      (cümlesi olan kullanıcı) ve `sent_flow_only` (yüzdesi atlanıp yalnız
      akışla giden) alanları. Kapalıyken haftalık özet birebir eskisi gibi.
- [ ] Firebase Console › Remote Config: `balina_radari_acik` = `true`
      (önce kendi cihazına koşulla). Açılışla AYNI sürümde sürüm notu + tur
      adımı yazılacak (bayrak kapalıyken yazılmadı: görünmeyen özellik
      duyurulmaz).
## ✅ 2026-10-04/05 oturumu — cihazda senin bakacakların

Kod ve sunucu tarafı bitti (PR #85–#89, 0102–0105 iki sunucuda). Emülatörde
görülemeyenler — gerçek cihazda bak:

- [ ] **Kaydı sonuna kadar götür (yeni e-posta hesabı):** beş metin (Koşullar,
      Gizlilik, KVKK, Açık Rıza, Yatırım Uyarısı) tek tek açılıp sonunda
      onaylanır → kutu → Kayıt Ol → OTP. OTP sonrası yatırım uyarısı ekranı
      ÇIKMAMALI. Sunucuda: `select * from yasal_onay_durumu where user_id =
      '<yeni id>';` → beş tür + kayıt kutusu `guncel_mi = true`; `kayit`
      kanalında `yatirim_uyarisi` ve `degiskenler.sonuna_kadar_okundu = true`.
- [ ] **Apple / Google ile ilk giriş (iOS):** onay ekranı → beş satır, her
      biri sonuna kadar okunup onaylanır → kullanıcı adı ekranı (aynen kalır).
- [ ] **Eski hesapla giriş (1.3 sürümüyle):** "Güncellenen belgeler" bir kez
      çıkar, dört belge 1.3; onaydan sonra bir daha sorulmaz. 1.2/1.1 taşıyan
      eski sürümde kapı HİÇ açılmamalı (çift onay yok kuralı).
- [ ] **TalkBack / büyük yazı (×2):** Koşullar'ı yalnız kaydırma hareketiyle
      sona getirip onaylamak mümkün olmalı (kilitlenme yok).
- [ ] **Yarış düellosu tam hâli:** ortağın da portföyü olan iki hesapla
      Performans › Yarış › Ortaklarım → taç zıplaması, kıvılcım, lider şeridi;
      gerçek cihazda avatar parıltısı ve akıcılık.
- [ ] **Zirve rıza kartı** küçük ekranda: sona gelmeden "Katılıyorum" kapalı.
- [ ] **Firebase Console:** `yeniden_onay_kapisi = false` KALICI kalsın
      (2026-10-04'te yapıldı; geri açma).
- [x] **Bayrak temizliği PR'ı** (#92, birleşti) (dal `feat/bayrak-temizligi`): 15 bayrak ve eski
      kod yolları silinir; birleşince bu özellikler artık Console'dan
      KAPATILAMAZ. Yayın sorunsuz oturduktan sonra birleştir.
- [ ] **Tokyo Auth güvenlik kaydı:** 0105 sonrası 90 günden eski kayıtlar her
      gece silinir; ilk silme ~2026-10-27/28. Eski IP geçmişi gerekiyorsa
      önce dışa aktar.

## ⏳ 2026-10-05 Saklama süreleri + belgeler 1.3 (0105) — dal `feat/saklama-1-3` (yerel, push yok)

Kullanıcı kararı (2026-10-05): *"Önerilerin hepsini uygula."* Süresiz iki
kayıt artık otomatik silinir: **Supabase Auth güvenlik kaydı**
(`auth.audit_log_entries`: IP, cihaz/tarayıcı) **90 gün**, **anonim hesap
silme kaydı** (`account_deletion_log`) silmeden sonra **3 yıl**. Koşullar,
Gizlilik, KVKK ve Açık Rıza Metni **1.3**: yeni süreler + "her onay metni
tam gösterilir, sonuna kadar okunur, onay en altta verilir" (zorunlu okuma).
Silme formu (web) ve EN Terms/Privacy (1.3) + GDPR Notice (1.2) aynı.

**Dağıtım sırası (ters sırada yeni istemcinin onayı reddedilir, kapı her
açılışta yeniden sorar):**
- [ ] 1. `supabase/migrations/0105_saklama_sureleri_belgeler_1_3.sql` → **iki
      sunucuya** (`supabase-deploy.yml`, hedef `ikisi`; Frankfurt → Tokyo).
      Migration fonksiyon sahibinin (`postgres`) `auth.audit_log_entries`
      üzerinde DELETE yetkisi yoksa BİLEREK düşer (her gece sessizce hata
      veren cron yerine). Doğrula (salt okunur):
      `select jobname, schedule, active from cron.job where jobname in ('auth-guvenlik-kaydi-saklama', 'hesap-silme-kaydi-saklama');`
      → Tokyo'da ikisi `true`, Frankfurt'ta (tüm cron kapalı kipi) `false`.
      `select tur, surum from yasal_metinler where surum = '1.3' order by 1;`
      → 4 satır; 1.2 satırları yerinde.
- [x] 2. `python tool/sema_esitlik.py` → ŞEMA EŞİT.
- [ ] 3. ANCAK SONRA uygulama (PR → main). Pages web'i de 1.3 ile yayınlar.
      1.2'yi onaylamış herkes bir sonraki açılışta kapıda "Güncellenen
      belgeler" + yeni "Neler değişti" notunu görür ve dört belgeyi TEK
      seferde onaylar. 1.2 taşıyan eski sürümler sunucuda 1.3'ü görünce
      kapıyı hiç açmaz (çift onay yok — `uygulamaEski`, test kanıtı
      `test/yasal_onay_service_test.dart` "0105").

**⚠️ Tokyo'da ilk silme:** dağıtım günü 90 günden eski güvenlik kaydı yok
(en eskisi 2026-07-29, 2399 satır). İlk satırlar **2026-10-27/28 gecesi**
(03:55 UTC) gider, sonra her gece 90 günü dolanlar. Geri alınamaz: o
tarihten önceki IP/oturum geçmişine ihtiyacın varsa (ör. açık bir kötüye
kullanım incelemesi) dağıtımdan önce dışa aktar. Frankfurt'ta 0 satır ve
işler kapalı doğar.
**Yan etki:** yönetim panelinin Güvenlik ekranı ve kayıt hunisinin "ilk
giriş" adımı 90 günden eskiyi artık göremez (`TECHNICAL_DEBT.md`).

## ⏳ 2026-10-04 Zorunlu okuma (0104) — dal `feat/zorunlu-okuma` (yerel, push yok)

Onay istenen her metin TAM gösterilir, sonuna kadar kaydırılmadan onay
açılmaz; bayrak `zorunlu_okuma` (Remote Config, varsayılan AÇIK).

**Dağıtım sırası (ters sıra kayıt onaylarını düşürür):**
1. `0104_kayitta_yatirim_uyarisi.sql` İKİ sunucuya (`supabase-deploy.yml`,
   hedef `ikisi`). Yalnız `yasal_onay_kaydet`'in `kayit` kanalına
   `yatirim_uyarisi` ekler; geriye uyumlu.
2. `python tool/sema_esitlik.py` → ŞEMA EŞİT.
3. ANCAK SONRA bu dalın istemcisi (main'e birleşme). 0104'süz sunucuda yeni
   istemcinin kayıt onay çağrısı tümüyle reddedilir (tek işlem) — onaylar
   yazılmaz, yeniden onay kapısı sonraki açılışta sorar.

**Uzaktan kapatma:** Firebase Console → Remote Config → `zorunlu_okuma` =
`false`. (⚠️ `feat/bayrak-temizligi` birleşip yayımlanınca geçersiz: bayrak koddan kalktı, Console'dan kapatılamaz.) Kapalıyken ekranlar eski hâlinde; tek fark (bayraktan bağımsız):
e-posta kaydında yatırım uyarısı OTP'den sonra kendi ekranında tam metniyle
sorulur (eskiden gösterilmemiş tam metne onay kaydı yazılıyordu).

**✅ KAPANDI (0105, belgeler 1.3):** aşağıdaki cümle "Bu uyarının tam
metni kayıt sırasında (Apple veya Google ile ilk girişte açılan onay
ekranında da) size gösterilir; metni sonuna kadar okuduktan sonra en altta
onaylarsınız." oldu.
**Metin notu (sürüm artırmadan bırakıldı):** Koşullar ve Gizlilik §3'teki
"Bu uyarının özeti kayıt ekranındaki onay kutusunda yer alır; Apple veya
Google ile ilk girişte tam metni ayrıca gösterilir." cümlesi hâlâ DOĞRU ama
eksik (artık e-posta kaydında da tam metin gösteriliyor). Bir sonraki metin
sürümünde "kayıtta ve ilk girişte tam metni gösterilir" diye güncelle;
yalnız bunun için sürüm artırmak herkese yeniden onay kapısı açardı.

## ⏳ 2026-10-04 Yasal belgeler web ile tek kaynak (0103) — dal `feat/yasal-web-esleme` (yerel, push yok)

Karar: *"Webdekiyle de her zaman eşleyelim."* Uygulama artık web'deki tam
metni gösterir (`legal/tr/*.md` tek kaynak); Koşullar, Gizlilik, KVKK **1.2**,
Açık Rıza Metni yeni belge (1.2). Kayıttaki "açık rıza" bağlantısı Açık Rıza
Metni'ni açar; yeniden onay kapısı dört belgeyi ister. Web ile uygulama
`test/yasal_web_esleme_test.dart` ile CI'da kilitli.

**Dağıtım sırası (ters sırada yeni istemcinin onayı reddedilir ve kapı her
açılışta yeniden sorar):**
- [ ] 1. `supabase/migrations/0103_yasal_web_tek_kaynak.sql` → **iki sunucuya**
      (`supabase-deploy.yml`, hedef `ikisi`). Doğrula:
      `select tur, surum from yasal_metinler where surum = '1.2' order by 1;`
      → 4 satır (`acik_riza_metni`, `gizlilik_politikasi`, `kosullar`,
      `kvkk_aydinlatma`); 1.1 satırları yerinde.
- [x] 2. `python tool/sema_esitlik.py` → ŞEMA EŞİT.
- [ ] 3. ANCAK SONRA uygulama (PR → main). `main`'e girince Pages web'i de
      yayınlar (docs/ HTML 1.2). Yayınla birlikte 1.1'i onaylamış herkes bir
      sonraki açılışta kapıda "Güncellenen belgeler"i görür (bayraklar
      `yasal_onay_kaydi` + `yasal_kapi_en_yeni` açık).

**Karar: metin uygulamaya uyduruldu (2026-10-04).** Kullanıcı kuralı:
*"mahkemeye bişey sormayacağız, yeni bir versiyon geldiğinde sürüm güncelleyip
bunu müşteriye onaylatacağız. Ve sözleşmeler ve rızalarda uygulamada ne varsa
uyumlu olmalı."* Avukat sorusu YOK. 0103 dağıtılmadığı için 1.2 yerinde
düzeltildi: dört belge + çerez politikası + EN Terms/Privacy/GDPR + hesap
silme formu kod ve migration'lara karşı denetlendi; yetkili mahkeme şablonu,
"30 gün önce bildirim" vaadi, IP iddiası (onayda IP yok; oturum açma IP'si
Supabase Auth güvenlik kaydında), "analitik SDK'sı yok", "SQLite cache",
`kvkk-history`, Açık Rıza Metni'nin B/C/D kutuları, 365 gün portföy geçmişi
(gerçeği 730), 30 günde silme (gerçeği anında) düzeltildi; Firebase
Analytics/Crashlytics/Remote Config, Apple bildirim hizmeti, Gmail e-posta
altyapısı, Apple/Google ile giriş, Yarış, kayıt hunisi, kayıtlı cihazlar,
canlı etkinlik ve bildirim kayıtları metne girdi. Uygulamadaki silme
uyarısı da "30 gün içinde" yerine "hemen" diyor.

**Süreç kuralı (CLAUDE.md "Yasal metin tek kaynak"):** yeni veri işleme,
üçüncü taraf ya da saklama ekleyen her değişiklik aynı değişiklikte ilgili
`legal/tr/*.md`'yi günceller → sürüm artar → `python docs/_build_legal.py` →
INSERT üreteci → yeni migration → yeniden onay kapısı kullanıcıya sorar.

**Kalan, kodla ilgili kararlar (metin bugünkü gerçeği yazıyor):**
- [x] **Oturum açma güvenlik kaydı (IP, cihaz/tarayıcı):** ~~otomatik silme
      yok~~ → **KAPANDI (0105):** 90 gün, günlük cron
      `auth-guvenlik-kaydi-saklama`; metin 1.3.
- [x] **Anonim silme kaydı** (`account_deletion_log`): ~~0007'deki cron yorum
      satırında~~ → **KAPANDI (0105):** 3 yıl, günlük cron
      `hesap-silme-kaydi-saklama`; metin 1.3 süreyi yazıyor.
- [ ] **E-posta altyapısı:** metin "Google (Gmail)" diyor (bugünkü SMTP).
      Resend'e geçilirse aynı değişiklikte Gizlilik §5, KVKK §5.2, Açık Rıza
      A ve EN'leri güncelle → 1.3.
- [ ] **Kayıtta yatırım uyarısı kaydı:** e-posta kaydında
      `disclaimer_acceptances` gösterilmeyen tam metnin hash'iyle yazılıyor
      (kutuda yalnız özet var). Metin "özeti kayıt kutusunda" diyor; kayıt
      da özete bağlanmalı mı — kod kararı.
- [ ] **GDPR_NOTICE "yalnız Türkiye mağazasında dağıtılıyor"** iddiası
      mağaza ayarlarıyla doğrulanmalı (koddan görünmüyor).
- [ ] İngilizce: KVKK Aydınlatma ve Açık Rıza Metni'nin İngilizcesi YOK
      (`GDPR_NOTICE` KVKK'nın çevirisi değil, AB'ye özgü ayrı belge).
      Uygulama İngilizce arayüzde de Türkçe belge gösterir ve onay `tr`
      yazılır. EN Terms/Privacy "Source: TR 1.2" ile TR 1.2'nin çevirisi.

## ⏳ 2026-10-04 Sadeleştirme 2. parti — dal `feat/sadelestirme-2-tam` (yerel, push yok)

Kaynak: "sandık Sadeleştirme Listesi" artifact'i (11 madde). Sunucu/şema
değişikliği yalnız **0102 yasal onay kaydı** (dal `feat/yasal-onay-kaydi`,
aşağıda). **2026-10-04 kullanıcı kararı: bugünün 14 bayrağı AÇIK doğar**
("bugün yapılan tüm geliştirmeler için flagleri açık olarak mergele maine").
Bir özelliği uzaktan KAPATMAK için Firebase Console › Remote Config'e o
anahtarı `false` olarak ekle (uygulama yeniden yayımlanmadan çalışır).
(⚠️ `feat/bayrak-temizligi` birleşip yayımlanınca geçersiz: bayrak koddan kalktı, Console'dan kapatılamaz.) Aşağıdaki listenin tamamı ve `tek_onay_kutusu` için geçerli.
Liste ve ne açtıkları:
  - `ilk_varlik_kolay`: boş ana ekranda **Canlı fiyat vitrini** (₺0 kartı
    gizlenir), Varlık Ekle'de "Yazarak ekle" / "Ekstreden aktar", komisyon +
    not "Ayrıntı ekle" altında.
  - `bugun_karti_kiyas`: Bugün kartı **H** düzeni (hareket + enflasyon kıyası
    + en çok oynayan + hedef). Son 7 gün / artıdaki varlık / aylık özet /
    olay bu düzende yok.
  - `varlik_islem_cubugu`: varlık ekranında Al · Sat · Temettü çubuğu, dönem
    yüzdesi tek yerde.
  - `tek_ortak_secici`: Portföy / Hareketler / Takip'te Performans'la aynı
    segment seçici.
  - `tek_kiyas_yuzeyi`: varlık ekranının "Karşılaştır"ı Karşılaştır
    ekranını o varlık + dönemle açar (mevduat/BES eski seçicide kalır).
  - `siralama_tek_sayfa`: Yarış + Zirve tek "Sıralama" sayfası (Ortaklarım /
    Zirvedekiler). Havuz küçükken açmak isteğe bağlı.
  - `yaris_duello_arena`: tam iki kişilik yarışta Düello arenası (halat,
    taç, lider şeridi; 1H · 1A · 1Y). 3+ kişide kürsü + liste aynen.
  - `ortak_secimi_tasi`: Ana ekranda Birlikte / ortak seçiliyken Bugün
    kartından açılan Performans › Özet aynı seçimle açılır (kapalıyken her
    zaman Ben).
  - `performans_ayar_sade`: grafik tipi yalnız Çizgi/Mum, "Bugünkü
    portföyle" Ayarlar › Görünüm'de, Ayarlar grupları + katlanır Gelişmiş.
  - `karsilama_tanitimi` açıkken giriş ekranında Apple/Google düğmeleri
    formun ÜSTÜNDE (iOS'ta görünür; Android derlemesinde Google kimliği yok).
- Bayraksız gelenler: jargon ("Piyasanın kattığı" → "Fiyat etkisi",
  "Birikim değişimi" → "Toplam değişim", Özet başlıkları "Ne oldu? / Neden
  böyle? / Ayrıntılar / Daha fazlası", "Dağ" → "Alan", Bugün kartında
  "sadece fiyat etkisi"); tema yalnız Ayarlar'da (Profil'den kalktı);
  ölü kod ve okunmayan `paywall_variant` / `free_signal_slots_per_day`
  bayrakları silindi; köprüde "−₺0" artık "₺0"; Bugün kartında kıvılcım
  çizilince tutarın küçülmesi düzeltildi.
- [ ] **Hukuki karar:** kayıttaki iki onay kutusunu
      (koşullar + KVKK + 18 yaş / yurt dışı aktarım açık rızası) tek kutuya
      indirmek senin kararın (2026-10-04: avukata sorulmuyor). **Kod hazır,
      bayrak `tek_onay_kutusu` (dal `feat/sade2-tek-onay`).** Kutudaki
      cümle: "Yasal Koşulları, KVKK Aydınlatma Metni'ni ve 18+
      olduğumu kabul ediyorum; verilerimin yurt dışına aktarılmasına açık
      rıza veriyorum." (üç bağlantı cümle içinde: Koşullar, KVKK Aydınlatma,
      açık rıza → Açık Rıza Metni, 1.2'den beri). Açık rıza kaydı artık ayrı tutuluyor: 0102
      (`yasal_onay_kaydi` açıkken) kutu metnini ve belgeleri `yasal_onaylar`'a
      yazar.
- [ ] **Yasal metinler + kim neyi onayladı (0102) + yeniden onay kapısı** —
      dal `feat/yasal-onay-2` (worktree `PortfoyTakip-yasal2`), YEREL, push
      yok. İstekler: "bu metinleri de db de tutup her müşteri hangilerini
      onaylamış takip edilebilir olmalı" + (2026-10-04) "Metin değişirse her
      user'ın onayladığı rıza metni neyse o şekilde tutulması. Metin
      değiştikçe eski rıza metinleri de DB'de tutulmalı. Eski rıza metnini
      onaylayanlar için ilk login'de güncel doküman sunulup onay istenmeli."
      **Dağıtım sırası** (sen koşarsın; Claude canlıya dokunmaz):
  1. `supabase/migrations/0102_yasal_metin_onaylari.sql`'i **iki sunucuya**
     dağıt: GitHub Actions › `supabase-deploy.yml`, hedef `ikisi`
     (Frankfurt → Tokyo). Frankfurt token'ı 403 verirse yerel CLI
     (bkz. Frankfurt taşıması notları). 0102 `auth.users` üzerine bir
     BEFORE DELETE tetikleyicisi ve `yasal-onay-saklama` cron işi kurar
     (Frankfurt "tüm cron kapalı" kipindeyse iş kapalı doğar).
  2. `python tool/sema_esitlik.py` → "ŞEMA EŞİT" görmeden 3'e geçme.
  3. Kontrol (SQL Editor, salt okunur):
     `select tur, surum, dil, govde_hash from yasal_metinler order by tur;`
     → 9 satır; belgeler (`kosullar`, `gizlilik_politikasi`,
     `kvkk_aydinlatma`) **1.1**, kutular ve yatırım uyarısı 1.0.
     `select kanal, count(*) from yasal_onaylar group by 1;` → yalnız
     `aktarim` (eski yatırım uyarısı + Zirve rızaları).
     `select jobname, active from cron.job where jobname = 'yasal-onay-saklama';`
- [ ] **ŞİMDİ — Firebase Console › Remote Config: `yeniden_onay_kapisi` =
  `false` (KALICI, tüm kullanıcılar).** #85 sürümünün onay kapısı yalnız 1.1'i
  bilir ve sunucuda 1.2 olsa da 1.1'i onaylatır; #86 gelince kullanıcı ikinci
  kez onaylardı ("çift onay olmamalı" kuralı). #86'dan itibaren kapı yeni
  anahtar `yasal_kapi_en_yeni`'yi (varsayılan açık) okur ve sunucuda daha
  yeni metin varsa eski metni hiç onaylatmaz — kullanıcı yalnız en yeniyi,
  bir kez onaylar. Eski anahtarı geri açma.
  ⚠️ 2026-10-04: `yasal_onay_kaydi` ve `yasal_kapi_en_yeni` artık
  VARSAYILAN AÇIK — 4. ve 6. adımlar Console işi değil, uygulama yayımlanınca
  kendiliğinden açılır. Bu yüzden **0102 iki sunucuya uygulama mağazaya
  çıkmadan ÖNCE dağıtılmalı**; kapatmak için Console'a `false` ekle.
  (⚠️ `feat/bayrak-temizligi` birleşip yayımlanınca geçersiz: bayrak koddan kalktı, Console'dan kapatılamaz.)
  4. Firebase Console › Remote Config: `yasal_onay_kaydi` = `true` (önce
     kendi cihazın). Kapalıyken uygulama birebir eski; 0102'den ÖNCE açılırsa
     her kayıtta "fonksiyon yok" hatası Crashlytics'e düşer.
  5. Cihazda: yeni hesap aç (OTP'ye kadar) → `select * from yasal_onay_durumu
     where user_id = '<yeni id>';` → `kayit_kutu_kosullar`, `kayit_kutu_riza`,
     `kosullar`, `gizlilik_politikasi`, `kvkk_aydinlatma` için `guncel_mi =
     true`. Zirve'ye katıl → `zirve_riza` true; ayrıl → `geri_cekildi = true`.
  6. **Sonra** `yasal_kapi_en_yeni` = `true` (önce kendi cihazın). Yalnız
     `yasal_onay_kaydi` de açıkken etkili. Açılınca girişte: belgelerin
     güncel sürümüne (1.1) ve kayıt kutusu taahhütlerine onayı olmayan
     HERKES (yani bugünkü tüm kullanıcılar — sunucuda kanıtları yok) bir kez
     "Yasal belgeler" ekranını görür; Apple/Google ile ilk kez gelen de.
  - **Yönetici sorgusu** ("kim neyi onaylamış"):
    ```sql
    -- Güncel koşulları onaylamamış kullanıcılar
    select user_id, onaylanan_surum, guncel_surum, onay_at
      from yasal_onay_durumu
     where tur = 'kosullar' and not guncel_mi;
    -- Bir kullanıcının tam dökümü (metin ve gösterilen ülke dahil)
    select m.tur, m.surum, m.dil, o.onay_at, o.kanal, o.degiskenler,
           o.geri_cekildi_at, o.hesap_silindi_at
      from yasal_onaylar o join yasal_metinler m on m.id = o.metin_id
     where o.user_id = '<id>' order by o.onay_at;
    ```
  - **Metin değişince** (süreç `lib/services/yasal_metin_katalogu.dart`
    başında): sürümü + meta satırını + kapının "Neler değişti" notunu
    güncelle → `flutter test --run-skipped --tags arac
    tool/yasal_metin_uret_test.dart` → çıktıyı YENİ migration'a koy → iki
    sunucuya dağıt → istemciyi yayınla. Eski sürümü onaylayan herkes bir
    sonraki açılışta kapıda yenisini görür; eski onay ve eski metin satırı
    DB'de aynen kalır. Kilit testi sürüm artırılmadan değişen metni CI'da
    yakalar.
  - **Çözülen sorular (karar 2026-10-04):**
    - Hesap silinince onay ispatı → **karar: kalır.** `yasal_onaylar`
      auth.users'a bağlı değil; silmede `hesap_silindi_at` damgalanır,
      3 yıl sonra cron siler; Zirve rızası kaydı hemen silinir (Gizlilik
      §5.1). Yatırım uyarısı onayı (`disclaimer_acceptances`, cascade —
      dokunulmadı) silmeden önce `yasal_onaylar`'a taşınır.
    - Eski kullanıcılardan yeniden onay → **karar: evet**, girişte kapı
      (bayrak `yasal_kapi_en_yeni`).
    - Belgelerin sürümü → **karar: 1.1** (yürürlük 4 Ekim 2026). "1.0"
      adıyla birden çok farklı metin yayımlandığı için DB'ye "1.0" arşivi
      yazılmadı; DB'deki ilk belge sürümü 1.1.
    - KVKK Aydınlatma bağlantısı → **çözüldü:** kayıtta iki düzende de ayrı
      bağlantı, `LegalDocs.kvkk`'yı açar; Koşullar bağlantısının başlığı
      artık "Kullanım Koşulları". Okunan kutu cümlesi harfi harfine aynı
      (kutu sürümü 1.0'da kaldı).
    - Apple/Google girişinde kutular → **çözüldü:** kapı ilk girişte
      belgeleri + kayıt kutularının aynısını (18+, yurt dışı aktarım açık
      rızası) gösterir; zorunlu kullanıcı adı ekranı ondan SONRA aynen.
  - **Yasal metin soruları → karar: metin uygulamaya uyduruldu (2026-10-04).**
    Avukata sorulmuyor (kullanıcı kuralı). Saklama satırı, IP iddiası, "30
    gün önce bildirim" ve web/uygulama ayrışması 1.2'de gerçeğe göre yazıldı
    (ayrıntı: yukarıda "Yasal belgeler web ile tek kaynak (0103)"). Açık kalan
    tek konu kodda: kayıt yolundaki yatırım uyarısı kaydı (aynı bölümde).
- Not: Karşılaştır ekranındaki "Portföyüm" çizgisi para ağırlıklı değil
  (dönemde para yatırılırsa sıçrar); Özet'in getirisiyle aynı sayıyı
  vermez. Tek getiri diline çekmek ayrı bir iş (kıyas hesabı değişir).

## ⏳ 2026-10-04 Sadeleştirme 1. parti — dal `claude/project-thread-jpfk0o`

İstek (yasin): "kullanıcı adı kalsın, diğer değişiklikleri yapalım; onboarding
öncesi müşteri uygulama yetkinliklerini anlamalı; Performans çelişkili
olmamalı, seviyeye göre detay." Sunucu değişikliği YOK; iki yeni bayrak
**kapalı** doğar, kapalıyken uygulama birebir eski.

- [ ] PR'ı birleştir.
- [ ] TestFlight'ta bildirim izni: uygulamayı SİL-YÜKLE (iOS izni tek sefer
      sorar). Beklenen: açılışta ve girişte izin penceresi YOK; ilk varlığı
      ekleyince gelir. İzin ver → birkaç dakika içinde sabah brifingi/alarm
      push'u gelmeli (token ilk varlıktan sonra yazılıyor). Sorun çıkarsa
      Firebase'de `push_prompt_after_first_asset` = `false` eski davranışı
      (açılışta sor) geri getirir.
- [ ] Firebase Console › Remote Config: `karsilama_tanitimi` = `true` (önce
      kendi cihazın). (2026-10-04'ten beri varsayılan AÇIK; 2026-10-05 bayrak
      temizliğiyle koddan kalktı — Console adımı gereksiz.) Görmek için çıkış yap DEĞİL, uygulamayı silip yükle:
      tanıtım yalnızca bu cihazda hiç oturum açılmadıysa görünür.
      `demo_mode_enabled` Console'da `false` ise demo düğmesi çıkmaz; açmak
      önerilir.
- [ ] `seviye_anketi` = `true` (2026-10-05 bayrak temizliğiyle koddan
      kalktı — Console adımı gereksiz, davranış kalıcı): turda 3 soruluk anket, Ayarlar › Görünüm'de
      "3 soruyla seviyemi bul", Başlangıç'ta Performans'ta grafik tipi,
      "Bugünkü portföyle" anahtarı, MA20/LOG ve Özet › Derinlik gizlenir; zil
      her seviyede görünür. Orta/İleri değişmez.
- Bayraksız, herkese gelen: dönem etiketleri "Bugün · 1 hf · 1 ay · 3 ay ·
  6 ay · 1 yıl · 5 yıl"; "Simülasyon" → "Bugünkü portföyle"; Portföy ve
  Performans üst barından çıkış düğmesi kalktı (Ana + Profil'de duruyor);
  "Kayıtlı cihazlar" → "Giriş yaptığın cihazlar"; Performans › Grafik
  kartının manşeti artık Özet'le aynı "Paranın getirisi" (piyasa kazancı
  + %), alım/satım dahil bakiye değişimi ikinci satıra indi (karar
  "İkisi de getiri").

## ⏳ 2026-10-03 Hafta sonu GÜNLÜK'te dolar/altın düz değil (0101) — dal `claude/project-thread-fkhjy1`

Soru (yasin): "Neden düz çizgi peki. Değeri oynak değil mi?" → "Evet bunu
yapalım ama fiyat tutarlı ve doğru şeyi göstermeli." Uluslararası piyasa hafta
sonu kapalı, Yahoo serisi Cuma'da bitiyor; yurt içi kotasyon (truncgil) ise
oynuyor ama geçmişi tutulmuyordu. Sunucu artık 5 dk'da bir kaydediyor
(`yurt_ici_kotasyon`), GÜNLÜK şekli uluslararası seri sustuğunda oradan çizilir.
Bayrak **kapalı** doğar; yalnızca EKLER (eski sürümler etkilenmez).

- [ ] PR'ı birleştir.
- [x] **Supabase deploy, hedef `ikisi`:** fonksiyon `yurt-ici-kotasyon` + migration
      0101 (sıra fark etmez; cron ilk turda fonksiyonu bulamazsa 404 yazar, bir
      sonraki turda düzelir). Yeni secret YOK: `PRICE_ALERTS_CRON_SECRET` /
      Vault `price_alerts_cron_secret` paylaşılır. Frankfurt'ta cron'lar kapalıysa
      bu iş de kapalı doğar (0089 deseni).
- [ ] Bir hafta sonu kayıt biriksin. Kontrol (salt okunur):
      `select sembol, count(*), min(fiyat), max(fiyat) from yurt_ici_kotasyon
       where ts > now() - interval '1 day' group by 1;` — Cumartesi
      min ≠ max ise yurt içi fiyat gerçekten oynuyor demektir.
- [ ] Firebase Console › Remote Config: `hafta_sonu_yurt_ici_seri` = `true`
      (önce yalnızca kendi cihazın için). Kapatınca anında eski davranış.
- Not: hafta sonu GÜNLÜK yüzdesi = yurt içi kotasyonun bugün 00:00'dan beri
  değişimi. Piyasa bandı ise truncgil'in kendi "Change" yüzdesini gösterir; hafta
  sonu o yüzdenin neyi ölçtüğü `degisim_pct` kolonundan görülecek.

## ⏳ 2026-10-03 Kilit ekranı dakikada bir = Performans GÜNLÜK (0100) — dal `claude/canli-aktivite-performans-n33jkp`

Karar (yasin, 2026-10-03): "Canlı aktiviteler her zaman 1 dk'da bir performans
günlükle eş olmalı." Uygulama kapalıyken kilit ekranını sunucu tazeler; eskiden
istemcinin son yazdığı metni 5 dk'da bir aynen basıyordu (rakam donuyordu).
Yeni: istemci bir **tarif** yazar, sunucu onu canlı kotasyonla dakikada bir
ileri taşır (`_shared/canli_etkinlik.ts`). Bayrak **kapalı** doğar.

Dağıtım SIRASI önemli (eski sürümler etkilenmez; tarif yoksa davranış aynı):

- [ ] PR'ı birleştir → yeni iOS build TestFlight'a (Info.plist'e sık güncelleme
      izni `NSSupportsLiveActivitiesFrequentUpdates` eklendi).
- [x] **Supabase deploy, hedef `ikisi`:** ÖNCE fonksiyon `push-live-activity`
      (migration KAPALI), SONRA migration (0100: cron `*/5` → `* * * * *`).
      Ters sıra zararsız ama eski fonksiyon dakikalık çağrıda her satırı her
      dakika aynı metinle push'lar (boşa APNs bütçesi).
- [ ] Firebase Console › Remote Config: `canli_etkinlik_dakikalik` = `true`
      (önce yalnızca kendi cihazın için bir koşulla dene). Kapatınca anında
      eski davranış.
- [ ] TestFlight'ta: kilit ekranında Canlı Etkinlik açıkken uygulamayı tamamen
      kapat; seans içinde birkaç dakika bekle, rakam ve "Canlı" saati dakikada
      bir değişmeli. Uygulamayı aç → Performans › GÜNLÜK ile aynı rakam.
- Bilinen sınır: sunucu yalnızca uygulamanın o GÜN yazdığı tarifi ileri taşır.
  Gün içinde uygulama hiç açılmadıysa (ör. sabah 10:00'dan önce açılıp kapandı)
  yeni günün açılışını bilemez, eski davranışla son yazılı rakamı basar.
  Grafikte uygulama kapalıyken son noktaya tek çizgi çekilir (ara 5 dk
  noktaları uygulama açılınca gelir); rakamlar birebir aynıdır.

## ⏳ 2026-10-03 Grafik düz çizgiye dönmesin — dal `claude/fiyat-duz-cizgi-lrmny0`

**Ne:** Fiyat serisi bir an çekilemeyince grafik artık son ölçülmüş seriyle
çizilir (bellek + disk), düz çizgiye dönmez; tüm türler. Kripto için
`kripto-seri` fonksiyonu önbellekte seri varsa 5 sn'de bayat seriyi döner,
tazelemeyi arka planda bitirir; eksik/boş seri önbelleğe yazılmaz.

- [ ] PR birleşince **Supabase deploy**: hedef `ikisi`, migrations **kapalı**,
      functions **`kripto-seri`** (migration yok). Yanıt biçimi aynı; eski
      sürümler etkilenmez, onlar da hızlı yanıttan yararlanır.
- [ ] TestFlight'ta: kripto varlığın 1G/1H grafiğini birkaç kez aç-kapat;
      uçak modunda uygulamayı yeniden açıp grafiklere bak (son seri çizilmeli).

## ⏳ 2026-10-03 Kod e-postaları için kendi alan adı (SPF/DKIM) — ÖNCELİKLİ

**Neden:** Kayıt, şifre sıfırlama ve yeni cihaz kodu (0098) e-postaları şu an
**Gmail SMTP** ile `sandikapp.destek@gmail.com`'dan gidiyor. Emülatör testinde
(2026-10-03) kod **Outlook'ta Gereksiz'e düştü**; ayrıca ücretsiz Gmail'in günde
**~500 alıcı** sınırı var. Kod bulunamazsa kullanıcı yeni cihazda / kayıtta takılı
kalır — tek cihaz kuralı yayında olduğu için bu artık giriş yolunun parçası.
Geçici önlem: kod ekranında "Gereksiz / Spam klasörüne de bak" ipucu (main'de).

- [ ] **1. Alan adı al.** Öneri: `sandik.app` ya da `sandikapp.com`. Kayıt firması
      fark etmez (Cloudflare Registrar maliyet fiyatına satar; DNS de orada kolay).
      Alan adını söyle → kalan adımları o ada göre birebir yazarım.
- [ ] **2. Resend'e alan adını ekle** (resend.com, `sandikapp.destek@gmail.com`
      hesabı; rehber `docs/SUPABASE_SMTP_SETUP.md` Seçenek B). Bölge: **eu-west-1**
      (kullanıcılar Türkiye/Avrupa). Resend'in verdiği kayıtları DNS'e gir:
      - **SPF** — `send` alt alanında TXT (`v=spf1 include:amazonses.com ~all`) + MX
      - **DKIM** — `resend._domainkey` TXT (uzun anahtar)
      - **DMARC** — `_dmarc` TXT: `v=DMARC1; p=none; rua=mailto:sandikapp.destek@gmail.com`
        (birkaç hafta raporlar temizse `p=quarantine`'e çek)
- [ ] **3. Resend'de "Verify"** — DNS yayılımı dakikalar, en geç 24 saat.
- [ ] **4. API anahtarı** — Resend › API Keys › Sending access, yalnız bu alan adı.
- [ ] **5. İKİ projede** (Tokyo + Frankfurt) Supabase › Authentication › SMTP Settings:
      host `smtp.resend.com`, port `465`, user `resend`, password = API anahtarı,
      sender `noreply@<alanadı>`, sender name `sandık`. Sonra Auth › Rate Limits'te
      saatlik e-posta sınırını ihtiyaca göre yükselt.
- [ ] **6. Dene:** aynı adrese kayıt kodu, şifre sıfırlama kodu ve yeni cihaz kodu —
      Outlook/Hotmail **ve** Gmail gelen kutusuna düşmeli. İstersen
      mail-tester.com ile puan al (hedef ≥ 9/10).
- [ ] **7. Bitince:** `docs/SUPABASE_SMTP_SETUP.md`'ye hangi alan adı/gönderici
      kullanıldığını yaz; e-posta şablonları (`supabase/templates/`) değişmez.

## ⏳ 2026-10-03 Tek aktif cihaz + kayıtlı cihazlar (0098) — dal `feat/tek-cihaz`

Karar (yasin, 2026-10-03): "Aynı hesap aynı anda 2 cihazda açılamamalı, kayıtlı
cihaz listesi olmalı, mail OTP ile kontrol; listeden silme." Kod worktree
`PortfoyTakip-tekcihaz`'da, **push yok** (push onay kuralı). Sunucu kuralları yerel
Supabase'de gerçek GoTrue token'larıyla doğrulandı (25 SQL senaryosu + uçtan uca).

Dağıtım SIRASI önemli — e-posta şablonu migration'dan ÖNCE:

- [x] (2026-10-03, yasin; marka tasarımlı şablon) **İki projede** (Tokyo + Frankfurt) Supabase → Authentication → Email
      Templates → **Magic Link** şablonuna kodu ekle: `{{ .Token }}`
      (örn. "Giriş kodun: {{ .Token }}"). Yeni cihaz kodu bu şablonla gider;
      yalnız bağlantı içeren varsayılan şablonda kullanıcıya **kod gitmez** ve
      yeni cihazda giriş yapamaz. Kayıt/şifre sıfırlama şablonları zaten kodlu.
- [ ] Kod e-postası Outlook'ta Gereksiz'e düşüyor → yukarıdaki **"Kod e-postaları için
      kendi alan adı"** bölümü.
- [ ] Aynı yerde "Email OTP expiration" = 600 sn mi? (OTP ekranı 10 dk sayıyor.)
- [ ] Auth → Rate Limits: saatlik e-posta sınırı geçişte yeterli mi (her yeni
      cihaz bir e-posta).
- [ ] **0099'u iki sunucuya gönder** (test.sandikapp@gmail.com muafiyeti; aynı
      `dagitim0098` yöntemi, klasöre 0099'u kopyala). PR #72 ile birlikte yazıldı.
- [x] (0099 ile) Mağaza **inceleme hesabı** ve ortak test hesapları muaf tutulmalı (inceleyici
      e-postayı okuyamaz, aynı hesabı birden çok cihazda açar). İKİ sunucuda:
      ```sql
      insert into public.cihaz_kontrol_muafiyeti (user_id, neden)
      select id, 'magaza inceleme' from auth.users where email = '<inceleme hesabı>';
      ```
- [x] 0098 iki sunucuda (2026-10-03, yasin yerel CLI: Frankfurt → Tokyo; `sema_esitlik`
      ŞEMA EŞİT). Emülatör: 5554 ilk cihaz (kodsuz), 5556 kod ekranına düştü.
- [ ] Emülatörde kodu gir → 5554 "başka cihazda açıldı" ile çıkmalı; Ayarlar ›
      Hesap & Güvenlik › Kayıtlı cihazlar'da iki cihaz görünmeli, öbürü kaldırılabilmeli.
- [ ] Bilinçli kararları onayla: (1) hiç kayıtlı cihazı olmayan hesabın İLK cihazı
      kodsuz kaydolur (aksi halde güncellemede herkese aynı anda kod giderdi);
      (2) yeni cihaz kapısı uygulamadadır — şifreyi bilen biri ham API ile veri
      okuyabilir, kapı şifrenin yerine geçmez (sunucuda gerçek olan: tek aktif
      oturum ve kodsuz cihaz kaydı reddi).
- [ ] Not: kendi iki emülatörünü aynı hesapla yan yana kullanamazsın — biri
      diğerini çıkarır. Geliştirme hesabını muafiyete eklemek bir seçenek.
## ⏳ 2026-10-02 Müşteri testi düzeltmeleri — dal `fix/musteri-testi-116`, PUSH YOK

Rapor: claude.ai artifact "sandık 1.1.6 müşteri testi". Kod dört yerel
commit'te (worktree `C:/projects/PortfoyTakip-prodtest`), sunucu değişikliği
yok. Emülatörde doğrulandı; iPhone'a özgü kısımlar sende.

**Senin kararın gereken (koda dokunulmadı):**
- [ ] **Açılış logosu:** Android yerel açılış `sandik_icon.png` (eski iki büyük
      dalga) gösteriyor, Android 12+ bunu daireye kırpıyor; ardından uygulama
      içi yeni logo geliyor. Hangi logo marka? Seçince `splash_icon.png`
      dairenin güvenli alanına (çapın ~2/3'ü) sığacak şekilde yeniden üretilir.
- [ ] **iOS açılış ekranı beyaz:** `ios/Runner/Base.lproj/LaunchScreen.storyboard`
      arka planı `#FFFFFF`, `LaunchImage` 1×1 boş. Xcode'da: Assets'e
      `LaunchBackground` renk varlığı (açık `#F4F0E8`, koyu `#13201A` ya da
      uygulamanın koyu zemini) → storyboard arka planı bu renk. Xcode'suz
      elle storyboard düzenlemek TestFlight derlemesini kırabilir; bu yüzden
      yapılmadı.
- [ ] **"Çıkış yap" düğmesi her sekmenin başında:** onay soruyor, kaza yok;
      ama en görünür yeri kaplıyor. Yalnız Profil › Hesap'ta kalsın mı?
      (Mevcut işlevi kaldırmak olduğu için sormadan yapılmadı.)
- [ ] **Ekstrede komisyon:** motor komisyon sütununu tanımıyor, maliyet birim
      fiyattan. Komisyon maliyete eklensin mi? (Yeni davranış; sorulmadan
      eklenmedi.)

**iPhone'da kontrol (yalnız iOS):**
- [ ] **PrivacyInfo.xcprivacy:** dosya var ama `project.pbxproj`'ta referansı
      yok, pakete girmiyor olabilir. Son TestFlight yüklemesinden sonra Apple'dan
      ITMS-91053 "Missing API declaration" e-postası geldiyse Xcode'da dosyayı
      Runner hedefine ekle (Target Membership). Gelmediyse eklentilerin kendi
      bildirimleri yetiyor demektir.

## ⏳ 2026-10-02 ProGuard daraltması — gerçek cihazda 5 dakikalık kontrol

`android/app/proguard-rules.pro`'daki geniş keep'ler (Flutter, Firebase, GMS `{ *; }`)
kaldırıldı; Play indirme 17,7 → 17,0 MB. Emülatörde release build açıldı, Firebase/
Crashlytics başladı, sekmeler ve widget çökmedi — ama oturum açık olduğu için giriş
akışları denenmedi. Bir sonraki Play kapalı test / TestFlight build'inde telefonda:

- [ ] Çıkış yap → **Google ile giriş** → **Apple ile giriş** (iOS'ta R8 yok; Android'de Google)
- [ ] Bildirim ayarlarından test push'u gönder, telefona düşsün
- [ ] Remote Config bayrağı okunuyor mu (örn. Yarış görünürlüğü)
- [ ] Yerel bildirim (sinyal/alarm) göründü mü
- [ ] Ana ekran widget'ı güncelleniyor mu

Kırılan varsa belirti `ClassNotFoundException` / `NoSuchMethodError`; Crashlytics'te
görünür. Düzeltme: ilgili paket için **dar** keep satırı (gerekçesiyle), geniş `{ *; }`
geri gelmesin. Rapor: `docs/CPU_GPU_VE_BOYUT_RAPORU_2026_10.md` → "Uygulananlar".

## ✅ 2026-10-01 Yarış/Zirve ölçüsü → "Seçimlerinin getirisi" (TWR) — 0095 + `leaderboard-snapshot` İKİ SUNUCUDA

Karar (yasin, 2026-10-01, "Yarış Ölçüsü Kıyası" R1): sıralama ve Zirve
zaman ağırlıklı getiri; kendi satırında ek bilgi "Paranın getirisi"
(Performans ile aynı XIRR). Ortaklar arası Yarış beyan edilen tarihe
güvenir; Zirve ve genel sıralamada 3 günden fazla geriye tarihli kayıt
girildiği an sayılır.

- [x] Emülatör (5554): kuruldu, çalışıyor, çökme yok.
- [x] main'e birleşti: PR #57 (5de7371), CI 5/5 yeşil (taze yığında 0095 dahil).
- [x] Dağıtım (Claude, Actions 36918113396): Frankfurt → Tokyo, her
      sunucuda önce 0095, sonra `leaderboard-snapshot`; eşitlik: ŞEMA EŞİT.
- [x] Doğrulama (Tokyo): deneme koşusu 200 — 20 kullanıcı, 36 TWR satırı,
      30/30 seri. İlk gerçek koşu: Yarış 20, Zirve 8 satır yazıldı; eski
      simülasyon satırı 0; giriş anı boş varlık 0.
- [ ] Bil: Yarış genel havuzu ≥5 farklı gün, Zirve 8 kişi eşiği dolana
      kadar kısmi görünür. Eski kayıtların tarihine güvenildi (geçmişin
      sıfırlanmadı).
- [ ] Hukuki metin gözden geçirme (senin kararın): açık rıza metni Zirve
      için "portföy 5 günden eski" diyor; sunucu şartı hâlâ 5 gün ama
      seçimlerinin getirisi en az 30 günlük ölçüm ister. Ayrıca `assets`
      artık kaydın girildiği anı (`created_at`) tutuyor — amaç yarış
      hilesini önlemek. Aydınlatma metnine eklenmesi gerekip gerekmediğine
      bak (`legal/tr/KVKK_AYDINLATMA_METNI.md`, `ACIK_RIZA_METNI.md`).

## ✅ MATCH_PASSWORD DEĞİŞTİRİLDİ (2026-10-01)

Repo herkese açık; Fastfile keychain kilidini açarken `MATCH_PASSWORD`'ü
iOS — TestFlight Actions günlüğüne açık metin bastı (fastlane özet tablosu,
`security unlock-keychain -p ...`; GitHub kabuk kaçışlı değeri maskelemedi).
Bu parola imza sertifikası/profil reposunu (`MATCH_GIT_URL`) şifreler. Repoya
erişim ayrıca `MATCH_GIT_BASIC_AUTH` PAT'ı ister (günlükte görünmedi), yine de
parola açıkta sayılır. Günlüğe basma düzeltmesi: PR #46.

Yol (2026-10-01): yerel Ruby gerekmez, eski parolayı bilmen gerekmez —
GitHub Actions'ta `match-parola-degistir.yml` (eski parolayı mevcut secret'tan
okur, depoyu yeni parolayla şifreler, iki kez doğrular).

- [x] Git Bash: `openssl rand -hex 32` → çıktıyı parola yöneticisine kaydet.
      (Yalnız harf/rakam şart: eski paroladaki özel karakterler kabuk
      kaçışıyla değişip GitHub maskesinden kaçmıştı. Lane kontrol eder.)
- [x] GitHub → sandikapp → Settings → Secrets and variables → Actions →
      **New repository secret** → `MATCH_PASSWORD_YENI` = o değer.
- [x] Actions → **iOS — Match parolasını değiştir (tek seferlik)** → Run
      workflow → onay `DEGISTIR`. Koşu süresince main'e birleştirme yapma.
- [x] Yeşilse HEMEN: `MATCH_PASSWORD` → Update → aynı değer; sonra
      `MATCH_PASSWORD_YENI`'yi sil. (Bu ikisi arasında iOS derlemesi
      sertifikayı çözemez.) Kırmızıysa günlüğe bak: "Finished uploading
      files" satırı YOKSA depo değişmemiştir, `MATCH_PASSWORD`'e dokunma;
      VARSA depo yeni paroladadır, `MATCH_PASSWORD`'ü yine güncelle. İki
      durumda da günlüğü Claude'a ver.
- [ ] İstersen eski iOS — TestFlight koşularının günlüklerini sil.
- [x] Sonra Actions → iOS — TestFlight → Run workflow (main) ile doğrula.
- [x] **`MATCH_PASSWORD_YENI` secret'ını sil** — 2026-10-19 yasin: secret
      zaten yok. Yalnız tek seferlik `match-parola-degistir.yml` onu okur;
      bir sonraki parola değişiminde yeniden oluşturulur.

> Kanıt (Claude): değişim koşusu 36892103259 — eski parolayla çözüldü, yeni
> parolayla şifrelendi, kopyada ve depo yeniden indirildikten sonra yeni
> parolayla çözüldü (5 dosya). `MATCH_PASSWORD` 16:29'da güncellendi;
> TestFlight koşusu 36892363458 yeni parolayla yeşil (build 1785274431) ve
> günlükte `unlock-keychain -p` satırı yok (#46).

> Not (2026-10-01): TestFlight'ı durduran Apple Program License Agreement
> güncellemesi yasin tarafından kabul edildi; Business sayfasındaki AB DSA
> "trader" beyanı hâlâ bekliyor (AB'de yayın için gerekli, TestFlight'ı
> engellemiyor).

## ✅ 2026-10-01 Zirve rızası → anında ölçüm (0094) — İKİ SUNUCUDA

Karar (yasin, 2026-10-01, "Anında ölçüm"): rıza kalır; "Katılıyorum"a basınca
portföy akşam 18:40 cron'unu beklemeden o an ölçülür. Uygunluk şartları ve
8 kişi eşiği aynen. Uygulama sürümü gerekmez (yalnız sunucu).

- [x] Sıra: ÖNCE `leaderboard-snapshot`, SONRA 0094 — Tokyo Actions
      (15:16 fonksiyon, 15:18 migration), Frankfurt yerel CLI (aynı sıra).

## ⏳ 2026-10-01 BES otomatik katkı (0096): dal `feat/bes-otomatik-katki`, push YOK

İstek: katkı günü gelince aylık katkı o günün fon fiyatıyla kendiliğinden
eklensin, sonra "otomatik eklendi, tutarı güncellemek ister misin?" diye
sorulsun. Ekleme uygulamada yapılır (açılışta ve öne dönüşte), sunucuda cron yok.

- [ ] **Cihazda dene** (emülatör çizmiyor): BES ekle → aylık katkı + katkı
      günü + "Katkıyı otomatik ekle" açık. Var olan BES'te kartın altındaki
      anahtarı aç: bu ayın günü geçtiyse ve bu ay katkı yoksa hemen eklenmeli,
      kartta sarı soru kutusu çıkmalı. "Tutarı güncelle" → farklı tutar →
      lot ve devlet katkısı yeni tutara göre; "Tutar doğru" → soru kalkar.
- [ ] Onaylarsan: **0096 iki sunucuya, uygulama sürümünden ÖNCE**
      (Frankfurt → Tokyo, sonra `python tool/sema_esitlik.py`). İstemci yeni
      sütunları yalnız otomatik açıkken gönderir: şema yokken mevcut akışlar
      bozulmaz, ama otomatik açık BES açılışı hata verir.

## ✅ FRANKFURT EŞLENDİ (2026-10-01)

GitHub'daki ortak `SUPABASE_ACCESS_TOKEN` Frankfurt'ta **403** alıyordu (koşu
#44/#45); 0092–0094 önce yalnız Tokyo'ya gitti. Frankfurt ayağı yasin
tarafından yerel CLI ile koşuldu (Claude'un komut listesiyle; otomatik mod
Claude'un dağıtımını reddetti):

- [x] `leaderboard-snapshot` → `db push` (0092, 0093, 0094) → functions (tümü,
      `bildirim-karti` dahil).
- [x] `python tool/sema_esitlik.py` → **ŞEMA EŞİT** (cron açık/kapalı hariç).
      Bu, Tokyo'daki açık kontrolü de kapatır: parmak izinde iki tarafta
      `monthly-summary` = `30 7 3,4 * *`, `calendar-nudge-inflation*` yok.
- [x] `bildirim-karti` imzasız GET → iki sunucuda **403** (`verify_jwt`
      kapalı, kapı HMAC). Not: `curl -I` HEAD gönderir → 405, ölçüt değil.
- [x] **Ayrı token:** GitHub secret `SUPABASE_ACCESS_TOKEN_EU` (yalnız
      `sandikapp-eu` projesi, 2026-10-01). Deploy'un Frankfurt hedefi, eşitlik
      işi ve günlük `sema-esitlik.yml` onu kullanır (PR #51, birleşti).
      Doğrulama: `sema-esitlik.yml` koşu 36889658665 yeşil, iki taraf 1129
      satır, ŞEMA EŞİT — Actions artık Frankfurt'a erişiyor.

Frankfurt geçişe kadar canlı değil (cron kapalı), müşteri etkilenmez.

## ✅ 3 EKİM — aylık özet + TÜFE tek push (2026-10-01; iki sunucuda dağıtıldı)

Eylül özeti push'u 1 Ekim'de gitti ve Özet'te **Ağustos** enflasyonunu
gösterdi (TÜİK Eylül TÜFE'sini 3 Ekim'de açıklıyor). Ayrıntı:
proje dosyaları `denetim/AYLIK_OZET_ENFLASYON_2026-10-01.md`.

- [x] **PR #42'yi birleştir**, sonra Actions → Supabase deploy, dal `main`,
      hedef `ikisi`: migration **0093** + fonksiyonlar **`weekly-summary`**,
      **`fetch-inflation`**. Yeni secret YOK. Aşağıdaki bildirim kartı (0092,
      #41) da dağıtılmadıysa TEK koşuda birlikte: functions `all` ya da
      `weekly-summary fetch-inflation bildirim-karti check-price-alerts daily-brief`
      (db push 0092 → 0093 sırasıyla koşar).
- **Neden 3 Ekim'den önce:** dağıtılmazsa 3 Ekim'de eski düzen koşar:
      `fetch-inflation` 10:05'te ve `calendar-nudge` 10:15'te İKİ ayrı TÜFE
      push'u gider (bu çift push 0068'den beri vardı, canlıda hiç koşmamıştı).
- **Dağıtımdan sonra:** 3 Ekim 10:30'da tek push. Eylül özetini 1 Ekim'de
      zaten alan kullanıcıya yalnızca "Eylül enflasyonu %x" gider (ikinci özet
      yok); Kasım'dan itibaren herkes "▲ Ekim: piyasadan %x · enflasyon %y" alır.
- **Sıra önemsiz, çift push üretmez:** her yol aynı `inflation_push_log`
      kilidini alıyor. Kontrol: `select jobname, schedule, active from cron.job
      where jobname like '%monthly%' or jobname like 'calendar-nudge%';` →
      `monthly-summary` = `30 7 3,4 * *`, `calendar-nudge-inflation*` yok.
- İstemci: Özet yüzdesi artık ortalama sermayeyle; TÜFE kartı ayın adını
      yazar. Yeni sürümle gelir, eski sürümler etkilenmez.

## ⏳ 2026-10-01 Bildirim kartı ("C · Kart", yalnız yeni sürüm) — sunucu iki sunucuda ✅, iOS adımı açık

Karar (yasin, 2026-10-01): bildirimler C kartı tasarımına geçer ama **store
kullanıcıları etkilenmez** — kart yalnız `user_push_tokens.bildirim_surumu >= 2`
yazan yeni sürüm cihazlara gider; eski sürümlere giden FCM gövdesi birebir aynı
(`fcm_send_test` kilitler).

**Sunucu (iki sunucu, Frankfurt → Tokyo, `supabase-deploy.yml` hedef `ikisi`):**
- [x] **0092** — `user_push_tokens.bildirim_surumu` sütunu (yalnız ekleme,
      varsayılan NULL). Uygulama sürümünden ÖNCE dağıtılabilir; eski sürüm
      etkilenmez.
- [x] **Fonksiyonlar:** `bildirim-karti` (YENİ — `config.toml`'da
      `verify_jwt = false`; Android görseli oturumsuz indirir, kapıyı HMAC
      imzası tutar), `check-price-alerts`, `daily-brief`. Yeni secret YOK
      (imza anahtarı mevcut `SUPABASE_SERVICE_ROLE_KEY`). Sıra önemli değil:
      gönderenler sütun yoksa eski seçime düşer.
- [x] Dağıtım sonrası: `curl "$SUPABASE_URL/functions/v1/bildirim-karti?d=x&s=y"` (GET; `-I` HEAD'dir → 405)
      → **403** (401 ise `verify_jwt` uygulanmamış: deploy'a `--no-verify-jwt`).
- [x] Sonda `python tool/sema_esitlik.py` → ŞEMA EŞİT.

**iOS (2. adım — senin işlemin gerekiyor):** iOS görseli kendisi indirmez;
bunun için *Notification Service Extension* hedefi gerekir. Yeni bundle id
`com.sandik.app.NotificationService` → Apple Developer'da App ID kaydı +
match profili (`setup-match.yml`). Bu yapılana kadar yeni iOS sürümü de kartı
**metin olarak** gösterir (bozulma yok); Android kartı hemen gösterir.

## ⏳ 2026-10-01 İkinci tur — BES otomatik, Zirve açık rıza, halka arz, web, ekstre motoru

**Durum 2026-10-01 (Claude, kullanıcının açık onayıyla — "supabase push ve kodu
maine mergele"):** sunucu tarafı İKİ SUNUCUDA TAMAM; kod main'e birleştirildi
(TestFlight derlemesi main push'uyla tetiklenir). İzole worktree'den dağıtıldı:
başka oturumların commit'lenmemiş `_shared/positions.ts` değişikliği sunucuya
GİTMEDİ.

Kanıt: 0089/0090/0091 Frankfurt → Tokyo, doğrulama blokları temiz; Frankfurt'ta
açık cron yok (bes-parametre kapalı doğdu), Tokyo'da açık. `bes-parametre` kuru
koşu iki sunucuda 200 `okunan {2026, 396360, 79272, 20}`, `degisti:false`.
Canlıda bulunan arıza: Deno `fetch` EGM yanıtını "invalid HTTP header" diye
reddediyordu → ham TLS yolu eklendi (test: `hamYanitiCoz`). `leaderboard-snapshot`
Tokyo kuru koşu 200: zirve satırı 0 (rıza yok, beklenen), yarış 68/17 değişmedi.
`sema_esitlik.py`: ŞEMA EŞİT.

**Sunucu (iki sunucu, Frankfurt → Tokyo, `db push` + fonksiyonlar):**
- [x] **0089 + `bes-parametre`** — BES devlet katkısı sınırı/oranı artık EGM'nin
      resmî sayfasından her gün otomatik (katkı × oran = azami doğrulanmadan
      yazmaz). Yeni secret YOK: TÜFE çekiminin `INFLATION_FETCH_CRON_SECRET` /
      `inflation_fetch_cron_secret`'ını paylaşır. Dağıtım sonrası kuru koşu:
      `net.http_post(edge_function_url('bes-parametre'), cron_headers('inflation_fetch_cron_secret'), '{"dry_run":true}')`
      → `okunan: {yil:2026, …79272…}`. Frankfurt'ta cron kapalı doğar (kural).
- [x] **0090** — yarış snapshot saklaması 400 → 365 gün (politika "365" diyor;
      hiçbir okuyucu 365'ten eskiye bakmıyordu). İlk haftalık temizlikte
      365–400 gün arası satırlar silinir.
- [x] **0091 + `leaderboard-snapshot`** — Zirvedeki Portföyler AÇIK RIZAYA geçer.
      ⚠️ **Rıza kartını içeren uygulama sürümüyle birlikte** dağıt: 0091 mevcut
      zirve ölçümlerini siler (henüz kimse rıza vermedi) ve rızasız çağırana liste
      boş döner — eski sürüm kullanıcısı katılamaz, "havuz oluşuyor" görür.
      Fonksiyon 0091'den SONRA (yeni `zirve_rizalari` tablosunu okur).
- [x] Sonda `python tool/sema_esitlik.py` → ŞEMA EŞİT.
- [ ] **Bilinçli geçiş dönemi:** mağazadaki sürüm (rıza kartı yok) kullanıcıları
      Zirve'ye yeni sürüme kadar katılamaz; listeleri boş, "havuz oluşuyor" görür.
      Havuz 8 rızaya ulaşana kadar zaten boştu (Tokyo 6).

**Hukuk (hukukçuya göster):**
- [ ] **Zirve rızası karşılıklı:** listeyi yalnız katılan görür. "Açık rıza hizmet
      şartı yapılamaz" ilkesiyle ilişkisi — burada rıza, hizmetin konusu olan
      veri paylaşımının kendisi. Metinler: Gizlilik §5.1, KVKK §4/§5.3, Açık Rıza
      Metni E, Koşullar §2, GDPR (6(1)(a)); uygulama içi kart `ZirveRizaKarti`.
- [ ] **Veri yeri düzeltildi:** web metinleri Supabase için "ABD" diyordu; gerçek
      Japonya (Tokyo), Almanya'ya (Frankfurt) taşınıyor — düzeltildi. Kayıtta
      "ABD'ye aktarım" rızası vermiş kullanıcılar için yeniden rıza gerekip
      gerekmediğini sor (uygulama içi metin zaten gerçek ülkeyi yazıyordu).

**Yayın / mağaza:**
- [ ] **Web:** `docs/` yeniden üretildi (Zirve rızası + veri yeri); main'e
      push'la GitHub Pages yayınlar. Açılış sayfası artık derleyiciyle ezilmiyor.
- [ ] **Mağaza gizlilik beyanları:** kutucuk değişikliği GEREKMİYOR (anonim çıktı
      Play'de "paylaşım" sayılmaz; Apple'da ayrı kategori yok). Referans metin
      güncellendi: `store_listing/DATA_SAFETY_FORM.md`.
- [ ] **In-App Event'ler:** üç TASLAK ASC'de hazır (Kasım + Aralık enflasyon
      günü, yıl sonu özeti — kuru koşuyla doğrulandı 2026-10-01). ASC → Uygulama
      İçi Etkinlikler → her birini incelemeye gönder; **Kasım'ınki 20 Ekim'den
      önce**.
- [ ] **Halka arz otomasyonu:** `.github/workflows/halka-arz.yml` main'e girince
      her sabah 09:30 TR çalışır, değişiklik varsa PR açar. **Repo ayarı gerekli:**
      Settings → Actions → General → Workflow permissions → "Read and write" +
      "Allow GitHub Actions to create and approve pull requests". Liste bugün
      güncel (son arz NETGL).

**Ekstre motoru (PDF / Excel / CSV):**
- [ ] **Gerçek örnek dosyalar** — MKK e-Yatırımcı (Excel+PDF), Midas PDF ve
      kullandığın kurum(lar)ın ekstresi, `tmp/ekstre_ornekleri/` altına
      (tutarları değiştirebilirsin). Motor örneksiz, sentetik senaryolarla
      doğrulandı; gerçek dosyayla ilk deneme en değerli test.
- [ ] **Cihazda dene:** Toplu ekle › Ekstreden içe aktar › Dosyadan seç.
- [ ] **iOS derlemesi + boyut:** yeni yerel paketler `pdfrx` (PDFium) ve
      `file_selector` — CI iOS derlemesi yeşil mi, uygulama kaç MB büyüdü.

## ✅ 2026-10-01 "Piyasa kapalı" yalnızca borsa portföyüne — `push-live-activity` DAĞITILDI

Kod yerelde (commit/push YOK). Karışık portföyde (altın/döviz/kripto/mevduat
içeren) hiçbir yüzey "Piyasa/Seans kapalı" demiyor; yalnızca hisse/fon/BES
portföyünde görünür.

- [ ] **Emülatör/cihaz kontrolü (hafta sonu ya da 18:10 sonrası):** yalnız
      hisse portföyü → Bugün kartı "Piyasa kapalı · … açılır", widget
      "Piyasa kapalı • HH:mm". Hisse + altın ya da kripto → Bugün kartı alt
      satırı "Canlı", widget "Canlı • HH:mm", yeşil nokta.
- [x] **`push-live-activity` iki sunucuya** — 2026-10-01 (kullanıcı onayıyla,
      yerel CLI): Frankfurt v5, Tokyo v34. Doğrulama: Tokyo'da dağıtım sonrası
      ilk cron koşusu 200 `{"sent":2,"total":3}` (öncekiyle aynı); iki sunucuda
      secret'sız çağrı 401 (fail-closed, yeni kod açılıyor).
- [ ] **iOS derlemesi:** `SandikAttributes`/`SandikHomeWidget`/
      `SandikLiveActivity`/`LiveActivityPlugin` değişti; Windows'ta
      derlenemedi — CI iOS derlemesinde kontrol et.

## ✅ 2026-09-30 Vadeli mevduat + BES — 0088 + beş edge function (DAĞITILDI 2026-10-01)

**Durum 2026-10-01 (Claude, kullanıcının açık onayıyla, yerel CLI):** 1–5 TAMAM.

- [x] **1. Frankfurt göç** — `db push`: yalnız 0088, doğrulama bloğu temiz.
- [x] **2. Frankfurt fonksiyonlar** — analyze-signals, daily-brief,
      leaderboard-snapshot, temettu-yakala, observe-tefas-nav.
- [x] **3. Tokyo göç** — yalnız 0088, doğrulama bloğu temiz.
- [x] **4. Tokyo fonksiyonlar** — aynı beşi.
- [x] **5. Eşitlik** — `sema_esitlik.py`: ŞEMA EŞİT. Ana dizin Tokyo'ya bağlı.

Kanıt (iki sunucuda aynı): `sozlesmeler` + `mevduat_donemleri` var, RLS açık,
4 politika, `authenticated` GRANT'ları, `assets.sozlesme_id`, migration defteri
0088. Beş fonksiyon DB içinden Vault secret'ıyla `{"dry_run": true}` çağrıldı —
hepsi HTTP 200 (gönderim/yazma yok; daily-brief `sent` kuru koşuda yalnız
sayar). 0088 cron kurmuyor.

- [ ] **Cihazda dene (10 dk, dağıtımdan SONRA):** Varlık Ekle → Mevduat: banka
      + 250.000 + %42 + 32 gün → özet "+₺7.594,52" demeli; kaydet; varlık
      sayfasında dönem kartı. BES: şirket + birikim + bir emeklilik fonu %100
      (+ istersen devlet katkısı fonu); varlık sayfasında döküm ve hak ediş.
      Ana sayfa piyasa şeridi: uzun bas → tut/kaydır → bırak → akmaya devam.
- [x] ~~**Her Ocak:** BES sınırını elle ekle~~ — 2026-10-01 otomatik
      (0089 + `bes-parametre`, EGM'den günlük; yukarıdaki ikinci tur).

## ⏳ 2026-09-30 Karar tahtası 4–8 — kod yerelde (PUSH EDİLMEDİ)

Emülatörde kontrol et → onay → push. Ayrıntı: sohbet raporu.

- [ ] **Ekstre örnekleri (5.3/5.4/5.5 engelleyici):** MKK e-Yatırımcı portföy
      dökümü + aylık ekstre (Excel+PDF), Midas aylık ekstre PDF'i. Tutarlar
      değişebilir, başlıklar kalsın. `tmp/ekstre_ornekleri/` altına.
      Plan: `docs/KURUM_EKSTRESI_YAPILABILIRLIK_2026_09.md`.
- [ ] **KAP lisans yazısı (7.1):** `docs/KAP_VERI_LISANSI_2026_09.md` —
      `[köşeli]` alanları doldur, Borsa İstanbul Veri Dağıtım + MKK KAP
      Destek + bir veri dağıtıcısına (Matriks/Foreks) gönder.
- [ ] **In-App Event'ler (6.5):** push sonrası Actions → "App Store
      etkinlikleri (taslak)" önce kuru, sonra `uygula`. Claude kurar;
      taslakları ASC'de gör, incelemeye sen gönder. Yayın başlangıcı
      Kasım etkinliği için 20 Ekim. ASC'de Türkçe yerelleştirme yoksa `tr`
      metni atlanır (ASO maddesi).
- [ ] **iOS kilit ekranı widget'ı (4.x):** Swift bu makinede derlenmedi —
      ilk TestFlight derlemesi kırmızıysa log'u Claude'a ver. Telefonda:
      kilit ekranına basılı tut → Özelleştir → widget alanı → sandık.

## ⏳ 2026-09-30 Emülatör testi düzeltmeleri — elle yapılacaklar (PUSH EDİLMEDİ)

Rapor: `docs/EMULATOR_TEST_RAPORU_2026_09_30.md`.

- [x] **`daily-brief` + `analyze-signals` dağıtımı (iki sunucu) — 2026-09-30
  yerel CLI ile yapıldı.** Brifing push'u tek hisseyi anlatınca o hissenin
  ekranını açıyor; `analyze-signals` ortak `technical_analysis.ts` değiştiği
  için (teyitsiz kesişim açıklaması, #31) yeniden dağıtıldı.
- [x] **KARAR — Zirvedeki Portföyler rızası (KVKK):** 2026-10-01 kullanıcı kararı:
  açık rıza + uygulama içi açıklama. Kod yazıldı (0091, `ZirveRizaKarti`, metinler);
  dağıtım ve hukukçu teyidi yukarıdaki ikinci turda.
- [ ] **KARAR — fon birimi "lot" mu "pay" mı:** `miktar_birimi_test` fon → "lot"
  kilitliyor (senin verdiğin örnekler). Doğru terim "pay"; istersen değiştirilir.
- [ ] **Veri düzeltme (isteğe bağlı):** Silinenler'de eski `döviz`/`USD` kayıtları
  TL kurla girilmiş (ör. "$2.200 → ₺4,15M"). Tek seferlik migration ile
  `currency='TRY'`, `purchase_fx_rate=1` (iki sunucu). Yazılmadı.

## ✅ 2026-09-29 Büyüme özellikleri — bayraklar AÇIK doğar (2026-09-30)

Plan: `docs/BUYUME_OZELLIKLERI_TEKNIK_PLAN_2026_09.md`. 2026-09-30 kullanıcı
kararı ("hepsini çalışacak şekilde ayarla"): beş bayrağın varsayılanı `true`
(`ec3484f`), sürüm notu 1.1.6'ya eklendi. Console'da bir şey yapman GEREKMEZ.
Bir özelliği kapatmak için Console'a o anahtarı `false` olarak ekle (yayın
gerekmez) ve `surum_notlari.dart`'tan notunu çıkar. Tablo kayıt için:

| Sıra | Bayrak | Açınca sürüm notuna eklenecek (öneri) |
|---|---|---|
| 1 | `fund_report_card_enabled` | **Fon karnesi** — Fon ekranında fonun kendi kategorisindeki sırası (1 ay, yılbaşından beri, 1 yıl) ve kategori ortancasına farkı; portföy kartını açınca tek satır özet. |
| 2 | `ipo_calendar_enabled` | **Halka arz takvimi** — Profil → Halka arzlar. Kaynaklı liste; "Katıldım" ile lotunu halka arz fiyatı ve tarihiyle ekle. (Önce `docs/data/halka_arz.json` Pages'e çıkmalı — push ile olur.) |
| 3 | `lock_offer_after_first_asset` | Not gerekmez (yeni kullanıcı akışı); seviye sorusu da bu bayrakla gelir. |
| 4 | `dividend_capture_enabled` | **Temettülerini kaçırma** — Hisse ekranında son 12 ayın temettüleri; "Kaydet" ile tutar hazır gelir. Sunucu tarafı (0086 + `temettu-yakala`) AYRI dağıtılır, aşağıdaki bölüm. `temettu_stopaj_orani` değerini gir. |
| 5 | `demo_mode_enabled` | Not gerekmez (giriş ekranındaki "Önce bir göz at"). |

- [ ] Halka arz listesini güncel tut: `docs/README.md` "Halka arz verisi" prosedürü.

## ✅ 2026-09-29 Temettü yakalama + yıl sonu anı — 0086, 0087 (DAĞITILDI 2026-09-30)

**Durum 2026-09-30 (Claude, yerel CLI, kullanıcı onayıyla):** 1–4 ve 5 TAMAM.
Secret iki projede Vault + function (özetler eşit); 0086/0087 Frankfurt →
Tokyo; `temettu-yakala`, `calendar-nudge`, `daily-brief`, `analyze-signals`
ikisine; `sema_esitlik.py` ŞEMA EŞİT. Cron: Tokyo açık, Frankfurt kapalı —
Frankfurt'ta 0077'den kalan açık `snapshots-retention` yüzünden 0086/0087
yeni işleri AÇIK kurmuştu; üçü de `alter_job(active := false)` ile kapatıldı
(Frankfurt'ta açık iş: 0). Kuru koşu (DB içinden, secret dışarı çıkmadan
`net.http_post` + `{"dry_run":true}`): HTTP 200, "Pencerede temettu yok".
Bayrak açık doğuyor (7. adım gereksiz). Kalan: 6 (stopaj oranı, isteğe bağlı).

Özgün sıra (kayıt) — **iki projede de** (Frankfurt → Tokyo):

1. **Vault secret:** `temettu_yakala_cron_secret` — rastgele 32+ karakter.
   Yoksa `temettu-yakala` cron'u her akşam "Vault secret bulunamadi" ile düşer
   (fail-closed, yer tutucu tohum yok).
2. **Edge function secret:** `TEMETTU_YAKALA_CRON_SECRET` = aynı değer. Yoksa
   fonksiyon 503 döner. (Yıl sonu anı mevcut `CALENDAR_NUDGE_CRON_SECRET`'ı
   kullanır — yeni secret yok.)
3. **Actions → Supabase deploy → hedef `ikisi`, functions
   `temettu-yakala,calendar-nudge`** (0086 + 0087 aynı koşuda). Sonda
   `sema_esitlik.py` ŞEMA EŞİT demeli.
4. **Cron bayrağı:** 0086/0087 projede tüm işler kapalıysa yeni işi de kapalı
   kurar (Frankfurt kipi), açıksa açık. Dağıtım sonrası
   `select jobname, active from cron.job where jobname in ('temettu-yakala','calendar-nudge-year-end');`
   ile kontrol et; Frankfurt'ta `false`, Tokyo'da `true` olmalı.
5. **İlk koşu (kuru):** hedef projede SQL Editor'dan değil, curl ile
   `{"dry_run": true}` gövdesiyle `temettu-yakala` → `would_suggest` sayısı.
   Gerçek koşu cron'a bırakılır (her gün 19:00 TR).
6. **Firebase Remote Config:** `temettu_stopaj_orani` — güncel BIST nakit
   temettü stopajı (0..1, ör. `0.15`). Tanımlanmazsa (-1) öneri BRÜT kalır ve
   diyalog "net tutarı gir" der — yanlış değil, yalnızca bir adım fazla.
   Oranı mevzuattan sen doğrula; uygulama oran uydurmaz.
7. **Bayrak:** `dividend_capture_enabled` release'de kapalı. TestFlight'ta
   `true` yap, kart + diyalog + bildirim merkezi kaydını dene, sonra kademeli aç.
   Sunucu cron'u bayraktan BAĞIMSIZ push atar — bayrak kapalıyken push'un
   gitmesini istemiyorsan 3. adımı bayrağı açacağın güne bırak.
8. **Yıl sonu anı:** 26 Aralık 20:00 TR'de bir kez gider (yalnız kaydı olan
   kullanıcılara); `recap_enabled` Console'da kapalıysa afiş görünmez ve push
   boşa gider — Aralık'tan önce kontrol et.

## ⏳ 2026-09-29 Zirvedeki Portföyler anonim havuz — 0083 (iki projede dağıtıldı)

> **Durum 2026-09-29 (Claude):** 0083 + `leaderboard-snapshot` yerel CLI ile
> Frankfurt → Tokyo; `sema_esitlik.py`: **ŞEMA EŞİT**. Yeni cron yok (mevcut
> haftalık temizlik işi zirve tablolarını da siler). Havuz beyana dayanmaz
> (kullanıcı kararı): portföyü 5 günden, hesabı 7 günden eski herkes anonim
> olarak içinde. Yarış tabloları ve kuralları değişmedi.

Senin yapacakların:

1. **Hukuki gözden geçirme.** "Zirvedeki Portföyler" şu metinlere eklendi:
   Gizlilik Politikası §3.2, §4, **§5.1**, §7; KVKK Aydınlatma §2.3, §3,
   §4.2, **§5.3**, §6; Kullanım Koşulları §2 (uygulama içi
   `lib/screens/legal_doc_screen.dart` + `legal/tr|en/*.md`, GDPR Notice §3–4).
   Hukuki dayanak **KVKK 5(2)(c) + 5(2)(f)** yazıldı, açık rıza DEĞİL (katılım
   beyana dayanmaz). Hukukçuya göster; özellikle 8 kişilik küçük havuzda
   tanınabilirlik ve meşru menfaate itiraz hakkı (GDPR 21) ifadesi.
   **0084 ile genişledi:** fon türünde TEFAS fon kodu ve portföy içindeki
   payı da gösteriliyor (%1 altı ve kodsuz fonlar "diğer"de; ad resmi
   TEFAS listesinden, kullanıcının notu asla). Metinler buna göre
   güncellendi; somut fon karışımı parmak izine yaklaştığı için bunu
   hukukçuya ayrıca göster.
   **0085:** havuz şartına "portföyde en az 2 farklı varlık" eklendi
   (kullanıcı kararı); metinler güncellendi. Bu şartla Tokyo havuzu 6
   (eşik 8): zirve iki portföy daha şartı sağlayana kadar boş durumda.
2. **Web yayını:** `legal/*.md` değişikliklerini
   `yasincirali.github.io/sandikapp`'a yayınla (uygulama içi metin sürümle gider).
3. **Mağaza gizlilik beyanları:** App Store "App Privacy" ve Play "Veri
   güvenliği" formunda finansal bilginin (getiri %, tür payı %) diğer
   kullanıcılara anonim çıktı olarak gösterilmesinin mevcut beyanlarla uyumunu
   kontrol et.
4. ~~**Bilinen tutarsızlık:** Yarış snapshot'ları 400 gün, politika 365~~ —
   2026-10-01 0090 ile 365'e hizalandı (400'ün işlevsel karşılığı yoktu).

## ⏳ 2026-09-28 Yarış snapshot'ı sunucuda — 0081 + `leaderboard-snapshot` (iki proje)

> **Durum 2026-09-29 akşam (Claude):** secret'lar iki projede de üretilip yazıldı (function env + Vault), canlı koşu 200: 4 kullanıcı, dağılımlar uygulamayla örtüşüyor. Bu maddede yapılacak iş KALMADI; kart havuz 8 uygun kullanıcıya ulaşınca açılır (bugün 4).
>
> **Durum 2026-09-29 (Claude):** 0080 + 0081 iki projeye de yerel CLI ile
> push edildi (Frankfurt → Tokyo), `leaderboard-snapshot` iki projede dağıtıldı,
> `sema_esitlik.py`: **ŞEMA EŞİT**. Tokyo'da 4 kullanıcı opt-in olarak geri
> dolduruldu. **Açık kalan (senin):** madde 1 ve 2'deki secret'lar iki projede
> de YOK (`secrets list` 0, Vault 0) — cron secret'sız 503/"Vault secret
> bulunamadi" ile düşer. Madde 3 ve 4 tamam (Frankfurt'ta iki yeni cron
> `cron.alter_job(jobid, active := false)` ile kapatıldı — `update cron.job`
> postgres rolünde de 42501 verir, resmi yol alter_job). Madde 5 sende.

Zirve portföyler / küresel sıralama havuzu artık sunucuda günlük dolar.
Merge sonrası, **her iki projede** (Frankfurt → Tokyo):

1. **Vault secret:** `leaderboard_snapshot_cron_secret` — rastgele 32+ karakter
   (Dashboard → Project Settings → Vault → New secret). `cron_headers()` bunu
   okur; yoksa cron işi her gün "Vault secret bulunamadi" ile düşer (fail-closed).
2. **Edge function secret:** `LEADERBOARD_SNAPSHOT_CRON_SECRET` = aynı değer
   (Dashboard → Edge Functions → Secrets). Fonksiyon bu env yoksa 503 döner.
3. **Actions → Supabase deploy → hedef `ikisi`, functions `leaderboard-snapshot`**
   (migration 0081 aynı koşuda gider: `profiles.leaderboard_opt_in` sütunu,
   cron günde iki: 10:00 ve 15:00 TR — 0082, 400 günlük saklama).
4. Frankfurt'ta cron işleri geçişe kadar kapalı tutuluyorsa (`cron.job.active`),
   `leaderboard-snapshot` ve `leaderboard-snapshot-retention` için de aynı
   bayrağı uygula; şema eşitliği (`sema_esitlik.py`) cron `active` farkını
   zaten bilinçli sayıyor.
5. İlk koşuyu elle tetikleyip yanıtı kontrol et (SQL Editor, hedef projede):
   `select public.trigger_leaderboard_snapshot();` → `net._http_response`
   içinde `{"ok":true,"users":N,"roi_rows":…}`. Uygun havuz 5 gün sonra
   dolmaya başlar (0059 kuralı: 5 farklı gün).

## ✅ 2026-09-28 Küresel yarış bayrağı — Firebase Remote Config (KAPANDI 2026-09-28: console'da parametre yok, uygulama varsayılanı geçerli)

Uygulama içi varsayılan `global_leaderboard_enabled` artık **true**
(`remote_config_service.dart`). Firebase Console → Remote Config'de bu
parametre **tanımlıysa** oradaki değer uygulama varsayılanını ezer:
`false` duruyorsa `true` yap ve yayınla (ya da parametreyi sil; varsayılan
devreye girer). `percentile_strip_enabled` bilinçli olarak kapalı kalıyor.
Ayrıca 0080 migration'ı (kayıt formunda anonim kullanıcı adı denetimi) merge
sonrası **Actions → Supabase deploy → hedef `ikisi`** ile iki sunucuya gider.

## ✅ 2026-09-28 Kullanıcı adı — 0079 + analyze-signals/daily-brief (ikisi) (TAMAMLANDI 2026-09-28)

> Uygulandı: yerel CLI ile Frankfurt → Tokyo sırasıyla 0079 push + iki fonksiyon
> deploy; `sema_esitlik.py`: **ŞEMA EŞİT** (cron bayrağı hariç). Android Release
> AAB (#28) ağ hatasından düşmüştü, yeniden koşuldu ve geçti. **Açık kalan:**
> GitHub `SUPABASE_ACCESS_TOKEN` hâlâ Frankfurt'ta 403 (aşağıdaki eşitleme
> maddesine bak) — yenilenene kadar `sema-esitlik.yml` kırmızı döner.

Merge sonrası **Actions → Supabase deploy → hedef `ikisi`,
functions `analyze-signals daily-brief`**. Şema: kolon `profiles.username`,
yasaklı sözcük tablosu, tetikleyici, iki RPC. Migration kendi filtresini sınar
(`isik` geçer, `s1ktir` düşer…); öz-denetim kırılırsa deploy durur.
Fonksiyonlar: #27 (cc84cfd, 2026-09-28 15:37) `analyze-signals` ve paylaşılan
`_shared/price_history.ts`'i değiştirdi (kripto + tüm türler sinyalde);
`daily-brief` aynı paylaşılan dosyayı içe aldığı için bundle'ı değişti. Son
başarılı deploy 2026-09-25 (47069a5) ve Frankfurt Faz 2 (2026-09-27) bu
değişikliği taşımıyor — iki sunucuda da eski.

**Durum 2026-09-28 (Claude):** yerel CLI ile Frankfurt'a `db push --dry-run`
yalnızca 0079'u bekliyor; gerçek push otomatik modun "canlı dağıtım" kapısına
takıldı, elle koşulmalı. GitHub yolu Frankfurt'ta 403 veriyor (kısıtlı token,
aşağıdaki maddeye bak); token yenilenene kadar yerel CLI tek çalışan yol:
```bash
supabase link --project-ref ynwymnpdiwudrlxfrmuo && supabase db push        # Frankfurt (kanarya)
supabase functions deploy analyze-signals daily-brief --project-ref ynwymnpdiwudrlxfrmuo
supabase link --project-ref ybdbzouzhzwthjgwlbmk && supabase db push        # Tokyo (canlı) — link burada kalsın
supabase functions deploy analyze-signals daily-brief --project-ref ybdbzouzhzwthjgwlbmk
python tool/sema_esitlik.py                                                 # ŞEMA EŞİT görmeli
```

Sıra esnek: uygulama migration'dan ÖNCE yayına çıkarsa zorunlu ekran
açılmaz (sunucuda kolon yoksa istemci "bilinmiyor" sayar), deploy olunca
bir sonraki açılışta açılır. Migration önce giderse eski sürüm etkilenmez.

Sözcük listesine ekleme/çıkarma yeni bir migration'la
(`insert into kullanici_adi_yasakli …`) — panelden tek sunucuya yazma.

---

## ✅ 2026-09-28 İki sunucu eşitleme — 0076 (Tokyo) + 0077 + 0078 (ikisi) (TAMAMLANDI 2026-09-28 22:15 UTC)

> Uygulandı: Frankfurt 0077+0078, Tokyo 0076+0077+0078. `sema_esitlik.py`: **ŞEMA EŞİT** (947 satır; 34 tablo, 75 indeks, 103 kısıt, 57 politika, 69 fonksiyon). Tokyo cron → edge HTTP 200. **Açık kalan:** GitHub `SUPABASE_ACCESS_TOKEN` kısıtlı (Frankfurt 403) → tam yetkili token ile `gh secret set SUPABASE_ACCESS_TOKEN`; yoksa günlük `sema-esitlik.yml` kırmızı döner. `tasima-2026-09` token'larını iptal et.

Sıra önemli; 1 yapılmadan 2 kırmızı döner (kapı bilerek var).

1. **Tokyo Vault'a `project_url`** (Tokyo SQL Editor, tek satır — değer gizli değil):
   ```sql
   select vault.create_secret('https://ybdbzouzhzwthjgwlbmk.supabase.co', 'project_url');
   ```
   Yapılmazsa 0076 sonrası Tokyo'daki bütün cron'lar (push, alarm, TEFAS) durur.
2. **Dağıt:** Actions → *Supabase deploy* → hedef `ikisi`, functions `none`
   (ya da `gh workflow run supabase-deploy.yml --ref <dal> -f hedef=ikisi -f functions=none`).
   Frankfurt önce, sonra Tokyo, sonda *esitlik* işi yeşil olmalı.
3. Bilgi: 0077 Tokyo'da `snapshots`'ı saatliğe seyreltir — **14.878 → 860 satır**
   (kullanıcı-saat başına son değer; okuyanlar dönem özeti + haftalık özet,
   saatlik yeter). Geri alınamaz.

---

**Kapsam:** Yayın öncesi senin elden yapman gereken işler. Kod tarafı (Faz 1) tamam; bu liste deploy + hukuki + ticari adımları içerir.

---

## ✅ 2026-09-25 Kripto — 0074, 0075 + dört edge function (TAMAMLANDI)

> **Kapandı 2026-09-25 19:38:** deploy koştu (0073 de bu turda ilk kez uygulandı),
> secret iki yere girildi, `trigger_kripto_katalog()` çağrıldı. Doğrulama: katalog
> 369 coin (303 TRY paritesi), `kripto_fiyat` dakikada yazılıyor, Binance 200.
> 5. madde (hukuki not) bilgi olarak duruyor. Adımlar kayıt için bırakıldı.

Kripto fiyatını sunucu çeker (tek kaynak Binance: fiyat, grafik, katalog,
ad/logo), uygulama yalnızca Supabase'i okur. Uygulama tarafı sonraki
adımlarda gelecek; bu altyapı önce canlıya çıkabilir, kimseyi etkilemez.

1. **Sır üret ve iki yere yaz** (aynı değer):
   - Edge function secret: `KRIPTO_CRON_SECRET` (Dashboard → Edge Functions →
     Secrets, ya da `supabase secrets set KRIPTO_CRON_SECRET=...`).
   - Vault: `select vault.create_secret('<aynı değer>', 'kripto_cron_secret');`
   Sır yoksa fonksiyonlar 503 döner (fail-closed); cron her dakika
   `Vault secret kripto_cron_secret bulunamadi` hatası yazar.
2. **Deploy:** Actions → Supabase deploy → migrations=true (0074, 0075) ve
   functions=`kripto-katalog kripto-fiyat kripto-seri check-price-alerts`.
   `check-price-alerts` kripto alarmlarını `kripto_fiyat`'tan okuyor;
   yeniden dağıtılmazsa kripto alarmı hiç tetiklenmez.
3. **İlk katalog:** cron saatte bir (xx:10) kurar. Beklemek istemezsen SQL:
   `select public.trigger_kripto_katalog();` → bir dakika sonra
   `select count(*), count(*) filter (where parite='TRY') from kripto_varlik;`
4. **Doğrula:** `select kod, fiyat_try, gun_acilis_try, kaynak, guncellendi
   from kripto_fiyat order by guncellendi desc limit 5;` — `guncellendi`
   son bir dakika içinde. `guncellendi` ilerlemiyorsa Binance o bölgeden
   yanıt vermiyor olabilir (451): Edge Functions → kripto-fiyat → Logs'ta
   `binance ... 451` satırlarına bak.
5. **Hukuki not (hukuki görüş değil):** 7518 sayılı kanun kripto alım-satım/
   saklama yapan kuruluşları kapsıyor; fiyat gösteren takip uygulaması bu
   tanıma girmiyor. Uygulamaya "Binance'te al" düğmesi, referans linki
   KONMAYACAK. Play Console'da kripto beyanı sorulursa "borsa/cüzdan
   özelliği yok, yalnızca takip" diye işaretle.

---

## 📲 2026-09-21 "pushlar çalışmıyor" — 0069 `db push` + cihazda doğrulama

**Teşhis (canlı, 2026-09-21 17:00 UTC).** Cron altyapısı sağlam: 23 iş aktif, son
100 yanıt `200`, pg_net kuyruğu boş; akşam brifingi 15:30 UTC'de bir kullanıcıya
gitti, sinyal push'u sana 12:00 TR'de gitti (`signal_preferences.fon.last_notified_at`).
**Kırık olan senin cihazının token kaydı:** `db_logs` 664946 — iOS,
`SupabaseService.upsertPushToken` → `42501 new row violates row-level security
policy (USING expression)`. Token satırı aynı telefonda daha önce giren başka
hesaba ait; upsert `on conflict do update` yoluna düşüp o satıra takılıyor.
Sonuç: sana push yazılmıyor, öteki hesabın brifingi senin telefonuna düşüyor.

**Çözüm koda girdi, canlıya SEN alacaksın** (auto mode canlıda geri alınan
denemeyi bile reddetti):

1. **Migration `0069_push_token_devralma.sql`** → Actions → Supabase deploy →
   `db push` (dry_run=true ile "0069 pending" gör, sonra gerçek). Migration
   kendi GRANT/SECURITY DEFINER denetimini yapar; kırılırsa oraya bak.
2. **Uygulama** — `upsertPushToken` artık `claim_push_token` RPC'sini çağırıyor.
   Eski sürüm (TestFlight'taki) hâlâ doğrudan upsert yapar → 0069 sonrası da
   aynı 42501'i alır. Yeni build TestFlight'a çıkana kadar geçici: SQL Editor'da
   `delete from user_push_tokens where user_id <> '<senin id>' and device_id in
   (select device_id from user_push_tokens where user_id = '<senin id>');` — ya
   da telefondan çıkıp yeniden gir (çıkış `stop()` kendi satırını siler; ama
   öteki hesabın satırını silmez, o yüzden RPC şart).
3. **Doğrula:** uygulamayı aç, Ayarlar → Push Teşhisi'nde token görünüyor;
   SQL: `select platform, device_id, updated_at from user_push_tokens where
   user_id = '<senin id>'` → bugünün damgası. `db_logs`'ta
   `SupabaseService.upsertPushToken` için `is_error=false`, `op='RPC'`.
4. Test push: Ayarlar → Push Teşhisi → sinyal analizi tetikle, ya da SQL
   `select public.trigger_daily_brief();` (bugün brifing aldıysan de-dup'a
   takılır — `daily_brief_log`'dan bugünkü satırı sil).

### Push matrisi — 2026-09-21 17:00 UTC canlı ölçüm

| Push | Cron | Durum | Not |
|---|---|---|---|
| Sinyal (`analyze-signals`) | her saat 10–18 TR | ✅ sana bugün 12:00'de gitti | `passed_threshold:1, sent:0, skipped_by_dedup:1` = sinyal değişmedi, tasarım gereği |
| Günlük brifing sabah | Sa–Cu 09:45 TR | ✅ 17/18 Eylül iki kullanıcıya gitti | **Sana hiç gitmez:** brifing yalnızca BIST hissesi olanlara (sende 0 hisse) ya da ortağın o gün alım yaptıysa |
| Günlük brifing akşam | Pzt–Cu 18:30 TR | ✅ bugün 1 gönderim, 1 eşik altı | `brief_slot='evening'` olanlara; sen `morning` |
| Haftalık özet | Pzt 09:45 TR | ⚠️ bugün `weekly_summary_log`'a satır düşmedi | Yanıt pg_net'te silinmiş (≈6 saat saklıyor). Atlama sebepleri: hafta içinde varlık eklediysen `skipped_flow`, hareket <%2 `skipped_quiet`, uçlarda 48 saat snapshot yoksa `skipped_coverage`. Aşağıdaki kuru koşuyla gör |
| Aylık özet | ayın 1'i 09:30 TR | ✅ 20 Eylül elle test sana geldi | sıradaki 1 Ekim |
| Fiyat alarmı | */30 08–21 TR | ✅ `checked:11, priced:7` = 7 sembolün 7'si fiyatlı | `priced` alarm değil SEMBOL sayısıdır; hedefe ulaşan yok. Kanarya 20 Eylül 16:30'da bir kez kısmi öttü (altın 2/3), geçici |
| Takip listesi hareketi | Pzt–Cu 18:25 TR | ✅ "eşiği aşan hareket yok" | |
| TÜFE günü + takvim | ayın 3'ü | ⏳ sıradaki 3 Ekim | 20 Eylül'de deploy edildi, canlıda hiç koşmadı |
| Live Activity | 5 dk | ✅ 8/8 | APNs doğrudan |
| Ortak daveti | anlık | — | on-demand |

**Haftalık özet kuru koşusu (SQL Editor, gönderim yapmaz; Claude'un auto
mode'u `net.http_post`'u reddediyor):**
```sql
select net.http_post(
  url := 'https://ybdbzouzhzwthjgwlbmk.supabase.co/functions/v1/weekly-summary',
  headers := public.cron_headers('weekly_summary_cron_secret'),
  body := '{"source":"manual","dry_run":true}'::jsonb,
  timeout_milliseconds := 60000);
-- 10 sn sonra:
select content from net._http_response order by id desc limit 1;
```
`skipped_flow`/`skipped_quiet`/`skipped_coverage` sayıları kimin neden
atlandığını söyler; `failures` doluysa o gerçek arıza.

**Cihazda "gerçekten gelsin" testi (yeni build + 0069 sonrası):** Ayarlar →
Push Teşhisi → sinyal analizini `dry_run` olmadan tetikle; sinyal değişmemişse
`delete from signal_state where user_id = '<senin id>';` sonra tekrar tetikle.

## ⚖️ 2026-09-21 App Store uyuşmazlığı — "Sandık: Varlık Takibi" (ID 6793574880) taklit bildirimi

**Durum:** Apple Legal "App Store Content Dispute" formu 21 Eylül 2026'da gönderildi
(kısa metin, 983 karakter). Apple e-postayla **referans numarası** döner; bundan
sonraki her yazışma o e-postaya yanıt olarak, konu satırında referans numarasıyla.
Formu ikinci kez doldurma. Apple hakem değildir: şikâyeti karşı geliştiriciye
iletir ("kendi aranızda çözün"); yanıt gelmezse ya da çözüm yoksa kaldırma kararı
Apple'da.

**Kanıt paketi hazır:** `tmp/dispute_2026-09-21/` (gitignore'da, repoya girmez)
- `sandik_dispute_notice.html` — tam metin (referans numarası gelince e-postaya ek)
- `sandik_dispute_form_description.txt` / `_1000.txt` — düz metin sürümleri
- `biz_ss1.jpg` + `rakip_ss1.jpg` — ana ekran yan yana (tasarım iddiasının dayanağı)
- `biz_icon.jpg` + `rakip_icon.jpg` — ikonlar FARKLI; ikon iddiası yapılmadı, yapma
- `rdap_sandik_app.json` — alan adı kaydı 14 Mart 2026 (en eski öncelik kanıtı)
- `git_history.txt` — ilk commit 11 Nis, ikon/tasarım 7 May, marka+bundle 3 Tem 2026
- `itunes_lookup.json` — iki uygulamanın mağaza yayın tarihleri (10 Tem / 30 Ağu UTC)

**Senin sıradaki adımların**
1. **Apple referans numarası gelince** tam metni ve yukarıdaki dosyaları o e-postaya
   yanıt olarak gönder. Konu satırı: `[referans no] Sandık — evidence attachments`.
2. **TÜRKPATENT marka başvurusu — bugün.** "SANDIK", sınıf 9 (yazılım) + 36 (finans).
   Online başvuru turkpatent.gov.tr, ücret ~₺1.500–2.000/sınıf. Başvuru numarası
   alınca Apple yazışmasına ekle; "unregistered mark" ifadesi "application no. …"
   olur. Adın günlük Türkçe sözcük olması tescili zorlaştırabilir; ret gelirse
   itiraz süresi 2 ay.
3. **Karşı geliştirici seninle iletişime geçerse** yazılı kal, e-posta dışına çıkma;
   talep aynı: ad değişikliği + kopyalanan metin/ekran öğelerinin kaldırılması.
4. **14 gün sessizlik** olursa Apple'a referans numarasıyla durum sorusu.
5. Mağaza sayfası "sandık" araması ekran görüntüsünü haftada bir al (sıralama
   değişimi ve karışıklık kanıtı için) — `tmp/dispute_2026-09-21/arama_YYYY-MM-DD.png`.

---

## 🧭 2026-09-21 sadeleştirme turu — TestFlight testi + video/ekran görüntüsü kaydı

Kod: `feat/sadelestirme-2026-09-21`. Hiçbir özellik silinmedi; yer ve sıra
değişti. Plan ve yerleşim: https://claude.ai/artifact/7aCK2SKzeCF5Yrnn9DYoif

### Cihazda (10 dk)
0. **Bugün kartı — almanak düzeni (2026-09-21, seçenek A;
   https://claude.ai/artifact/7zsuzQpSAFfXcVTi5aVQd4)** — solda büyük gün
   rakamı + ay + gün adı; sağda "BUGÜN · sadece piyasa etkisi", altında
   günün hareketi (örn. "−₺13  %0,00") ve durum satırı ("Piyasa kapalı ·
   Pazartesi 10:00 açılır" / "Seans açık · 18:00 kapanış"). Seans açıkken
   sayının sağında küçük gün içi çizgi (320pt'te gizlenir). Altında defter
   satırları: "Enflasyona göre ····· −0,8 puan ›", "Geçen hafta ·····
   −%4,64 ›", "Hedef ····· Belirle ›", "Artıdaki varlık ····· 4 / 7"; her
   birinin altında tek satır açıklama. En altta yaklaşan tarih: "TÜİK
   enflasyonu · 3 Ekim ····· 13 gün". Kontrol: (a) "%%" yok; (b) hedef
   belirleyince satır "%64 · ₺540B" + ince çubuk olur; (c) gizli bakiyede
   yalnızca ₺ tutarlar "••••", yüzde/puan kalır; (d) hiçbir satır taşmıyor
   (iPhone SE dahil); (e) tur adımı "Bugün ne oldu?" yeni kartı anlatıyor.
1. **Ana ekran** — sıra: piyasa bandı → toplam kartı → Bugün kartı → dağılım
   → hareketler. Ayrı reel getiri / yüzdelik / haftalık şeritleri YOK; reel
   getiri ("+31,5 puan enflasyonun önündesin · yıllık") ve haftalık özet
   (Pzt–Sal sabit, sonra dönüşümlü) Bugün kartının satırları. Satıra dokun →
   Performans › Özet ilgili dönemde (1Y / 1H).
2. **Görünüm çipi** — ortağın varsa toplam kartının başlığında "Ben ▾" çipi;
   dokun → Ben / Ayşe / Birlikte sayfası. Ortak seçince eski şeritler o
   görünümde yine görünür (kart kişisel olduğu için ortak görünümünde yok).
3. **Performans › Özet** — üç başlık: BU DÖNEM, VARLIKLAR, DERİNLİK. Derinlik
   ileri seviyede açık, diğerinde katlı; dokununca açılır. Grafik'te
   Gerçek/Simülasyon anahtarı aynen duruyor.
4. **Profil** — Yarış kartının altında yüzdelik dilim şeridi (opt-in + 8 kişi
   dolunca görünür; şimdilik boş olması normal).
5. **Çan sayfası** — başlıkta "Alarmlarım" düğmesi → alarm listesi.
6. **Ayarlar** — Görünüm'de hedef satırı yok (Bugün kartından); Bildirimler'de
   "Sinyal ayarları" tek satır, sağında anahtar.

### Video ve mağaza görseli (senden kayıt, ~15 dk) — 2026-09-21 güncellendi
Tanıtım turu (uygulama içi) gerçek ekranların üstünde çalışır, kopya yüzey
yok → **kendiliğinden güncel**, iş yok. Mağaza kareleri ve önizleme videosu
ise gerçek cihaz kaydıdır (Apple 2.3.4) ve bu makinedeki emülatörler
Flutter'ı render etmiyor → **kayıt sende**, üretim bende.

Bayat olanlar: videonun 1., 2. ve 5. sahnesi + `set_c` 01_ana / 02_reel /
03_nereden kareleri (eski Bugün kartı, ayrı reel getiri şeridi, piyasa
bandı yok). Yeni build'de (70b9218 sonrası TestFlight) iPhone'da, demo
portföyle (`store_listing/DEMO_PORTFOY.md`), bakiye gizleme kapalı:
- **kayit.mov** — `store_listing/preview_video/CEKIM_SENARYOSU.md` §3'ü
  baştan sona (40 sn). Adım 1, 2, 5, 8 yeni ekranlara göre yeniden
  yazıldı; tümünü aynı oturumda çekersen toplam değer her karede aynı olur.
- **Ekran görüntüleri** (`screenshots/raw_v3/` üstüne yaz): `01_ana.jpg`
  ana ekran (piyasa bandı + toplam + Bugün kartı tam), `02_reel.jpg`
  Performans › Özet › 1Y BU DÖNEM reel getiri kartı, `03_nereden.jpg`
  aynı ekranda köprü kartı. 04–08 istersen aynen kalsın.
Dosyaları koyup söyle: `build_screenshots.py --v3` ile set_c'yi, Hyperframes
ile `brag-output-2026-09-18-store` kurgusunu (metinler/ses aynı, yalnızca
kaynak kareler) yeniden render ederim; mağaza metinlerindeki "Bugün kartı"
cümlesini de o turda güncellerim.

---

## 📲 2026-09-20 günlük giriş turu — TestFlight'ta test edeceklerin

Kod: `feat/gunluk-giris-2026-09-20`. Beş özellik: piyasa şeridi, takip
listesi hareketi push'u, TÜFE günü push'u, varlık eklerken alarm önerisi,
brifing saati (sabah/akşam). Sunucu: migration `0068` + `check-price-alerts`,
`daily-brief`, `fetch-inflation` fonksiyonları (deploy'u Claude koşar).

### Cihazda (TestFlight, 10 dk)
1. **Piyasa bandı** — ana ekranda hero kartın ÜSTÜNDE 30pt'lik kayan bant:
   Dolar · Euro · Gram altın · BIST 100, fiyat + günlük yüzde (▲ yeşil /
   ▼ kırmızı), soldan sağa sürekli akar (~17 sn'de bir tur). Dokun → durur
   ve elle kaydırılır; tekrar dokun → akar. iOS Ayarlar › Erişilebilirlik ›
   Hareket › "Hareketi azalt" açıkken bant durağan olmalı. Bant hiç yoksa
   fiyat kaynağı düşmüş demektir, söyle. Ayarlar › Tanıtım turunu yeniden
   izle → "Piyasa bir bakışta" adımı gelmeli (YENİ rozeti).
2. **Alarm önerisi** — + ile bir hisse/altın ekle ve kaydet. Portföy'e
   dönerken altta "X eklendi. Fiyatı izlemek için alarm kur?" bildirimi ve
   "Alarm kur" eylemi görünmeli; dokununca alarm sayfası o varlıkla açılmalı.
   Manuel fiyatlı varlıkta öneri gelmez (doğru davranış).
3. **Brifing saati** — Ayarlar › Bildirimler'de "Brifing saati" satırı,
   Sabah 09:45 / Akşam 18:30 seçici. Akşamı seç, uygulamayı kapat-aç,
   seçim kalmalı (sunucuya yazıyor).
4. **Takip listesi hareketi** — Portföy › Takip listesine oynak bir hisse
   ekle. İlk push hafta içi 18:25'te, yalnızca ±%5 üstü hareket varsa.
   Dokununca Portföy sekmesi açılmalı; çanda "TAKİP" rozeti.
5. **TÜFE günü** — ilk gerçek push 3 Ekim ~10:05 ("Eylül enflasyonu %x").
   Dokununca Özet açılmalı; çanda "TÜFE" rozeti. Öncesinde test etmek
   istersen söyle: `fetch-inflation`'ı kuru koşuyla değil, `inflation_push_log`
   satırını silip tetiklemek gerekir — bunu Claude yapar.

### Sunucu doğrulaması (Claude koşar, sen sonucu görürsün)
`cron.job`'da `watchlist-moves` = `25 15 * * 1-5`, `daily-brief-evening` =
`30 15 * * 1-5`; `profiles.brief_slot` sütunu; `app_notifications` CHECK
kısıtında `watchlist_move` ve `inflation_day`.

---

## 🚀 2026-09-20 büyüme turu — senin paralelde yapacakların

Kod tarafı bitti (`feat/buyume-turu-2026-09-20`): paylaşım/davet metninde
indirme bağlantısı + UTM, web sayfasında Safari akıllı banner + mağaza
düğmeleri, `/indir/` kapısı, Bugün kartı ölçümü, 5 adımlık ilk tur, boş
portföyde "ekstreden yapıştır", aylık özet push'u (0067), kısmi kanarya,
yarış havuzu sayısı, `unawaited` süpürmesi. Aşağıdakiler kod dışı.

### A. Android imzalı AAB provası — 4 GitHub secret + keystore (30 dk)

`android-release.yml` hiç koşmadı çünkü secret'lar yok (`gh secret list`:
ANDROID_* ve GOOGLE_SERVICES_JSON_BASE64 eksik). Play kapalı testine
girmeden bir kuru koşu şart.

1. Keystore (bir kez, §4.1 ile aynı; **yedekle** — kaybedersen Play'e
   güncelleme yükleyemezsin):
   ```bash
   keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 \
     -validity 10000 -alias upload
   ```
2. Secret'ları GitHub'a yaz (repo → Settings → Secrets → Actions, ya da CLI).
   Değerleri Claude'a YAZMA; komutları sen koş:
   ```bash
   gh secret set ANDROID_KEYSTORE_BASE64 --body "$(base64 -w0 upload-keystore.jks)"
   gh secret set ANDROID_KEY_ALIAS --body upload
   gh secret set ANDROID_KEY_PASSWORD        # sorunca yapıştır
   gh secret set ANDROID_STORE_PASSWORD
   gh secret set GOOGLE_SERVICES_JSON_BASE64 --body "$(base64 -w0 android/app/google-services.json)"
   ```
   (`google-services.json` Firebase Console › Project settings › Android
   uygulaması › indir; repoya KOYMA.)
3. Prova: Actions › "Android — Release AAB" › Run workflow (`build_apk`
   kapalı). Yeşilse artefakttan `symbols/` klasörünü indirip sakla.
   Kırmızıysa log'u Claude'a ver.

### B. Universal Links için alan adı kararı (10 dk karar, 1 gün yayılma)

Paylaşılan bağlantı `yasincirali.github.io/sandikapp/indir/`. Uygulamayı
doğrudan açması için AASA dosyası alan adının KÖKÜNDE olmalı; alt yolda
çalışmaz. İki seçenek:
- **`sandik.app` gibi özel alan adı** (yıllık ~1.000 ₺): GitHub Pages ›
  Custom domain'e yaz, DNS'te CNAME → `yasincirali.github.io`. Sonra
  Claude AASA + entitlements + manifest'i yapar (TECHNICAL_DEBT "Universal
  Links").
- **`yasincirali.github.io` kök reposu**: `yasincirali/yasincirali.github.io`
  adlı repo aç, `.well-known/` oraya gider. Ücretsiz ama marka dışı adres.
Kararı söyle; Apple Developer › Identifiers › `com.sandik.app` ›
**Associated Domains** yeteneğini de sen açarsın (match profil yeniler).

### C0. Küresel sıralama parametrik KAPALI (2026-09-21)
Uygulama varsayılanı `global_leaderboard_enabled=false` ve
`percentile_strip_enabled=false`: yüzdelik dilim, en çok kazandıranlar, solo
panel, Özet'teki benchmark kartı görünmez; ortaklar arası yarış açık.
Havuz 8'i geçince Remote Config'de iki anahtarı `true` yapıp Publish —
sürüm gerekmez. "N kişi yarışta" satırı kalktı (sayı yanlış anlaşılıyordu).

### C. Firebase Remote Config — iki parametre (5 dk)

Console › Remote Config › Add parameter (yoksa uygulama varsayılanı
kullanır, ama kapatma düğmesi elinde olsun):
- `review_prompt_enabled` = `true` (Boolean)
- `review_prompt_soft_gate` = `true` (Boolean)
- (var olmalı) `paywall_enabled` = `false`
Publish changes. İlk mağaza yorumları olumsuz gelirse `review_prompt_enabled`
→ `false` anında susturur.

### D. Aylık özet — ilk kuru koşu (deploy sonrası, 2 dk)

Main'e merge + `supabase-deploy` (migrations + `weekly-summary
check-price-alerts`) sonrası, gerçek gönderim OLMADAN:
```bash
gh workflow run supabase-deploy.yml -f migrations=false -f functions=none \
  -f sql="select jobname, schedule, active from cron.job where jobname in ('monthly-summary','weekly-summary','daily-brief') order by 1"
```
Üç satır, `monthly-summary` = `30 6 1 * *`, `active = t` olmalı. Gerçek ilk
gönderim 1 Ekim 09:30 (TR). O sabah çan sayfasında "AYLIK" rozeti +
push'a dokununca Özet › 1A açılmalı.

### E. TestFlight cihaz testi — bu turun görünen kısmı (15 dk)

Emülatör render etmiyor; gerçek cihazda:
1. Yeni hesapla giriş → tur **5 kart** olmalı, sonuncusu "Hazırsın" ve
   Varlık Ekle açık kalmalı. Ayarlar › Tanıtım turunu yeniden izle → tam tur.
2. Boş portföyde "Ekstreden / CSV'den yapıştır" düğmesi + alt ipucu görünmeli.
3. Performans › Özet › Paylaş → metin **son satırda bağlantı** taşımalı; bağlantıya
   dokununca `/indir/` sayfası açılmalı (iOS'ta 0,6 sn sonra App Store).
4. Profil › Ortak kodu paylaş → mesajda bağlantı `?kod=XXXX`; sayfa kodu
   büyük yazmalı.
5. Ana ekran Yarış kartı → "N kişi katıldı · sıralama 8 kişide açılır".
6. Firebase › Analytics › DebugView (cihazı debug moda al) → `today_row_shown`,
   `today_row_tapped`, `goal_set` düşmeli.

### F. Web sayfası (otomatik, kontrol 1 dk)

Merge'den 1–2 dk sonra https://yasincirali.github.io/sandikapp/ — iPhone
Safari'de üstte "sandık — App Store'da aç" şeridi, sayfada App Store düğmesi;
https://yasincirali.github.io/sandikapp/indir/?kod=TEST kod kutusunu göstermeli.

---

## 📣 YENİ: "Yenilikler" (What's New) — her sürümde yapman gereken TEK iş

**Kullanıcı isteği.** Güncelleme sonrası neyin değiştiği uygulama içinde
görünüyor; ana özellikler tanıtım turuna da giriyor.

### Her yeni sürümde: `lib/config/surum_notlari.dart`

Listenin **başına** yeni bir `SurumNotu` ekle. Tek kaynak orası; başka
hiçbir yere dokunmana gerek yok.

```dart
SurumNotu(
  surum: '1.1.6',          // YAYINLANACAK sürüm (pubspec'i ELLE bump etme)
  tarih: 'Ekim 2026',
  onemli: true,            // true → güncelleme sonrası KENDİLİĞİNDEN açılır
  baslik: 'Tek cümlelik özet',
  yenilikler: [
    Yenilik(
      ikon: YenilikIkonu.bildirim,
      baslik: 'Kısa başlık',
      aciklama: 'Kullanıcının fark edeceği şey, somut ve kısa.',
    ),
  ],
),
```

⚠️ **`surum` pubspec ile eşleşmezse not HİÇ gösterilmez** (sessiz). Ama
pubspec'i elle bump etme — fastlane CI'da yapıyor. Buraya **yayınlanacak**
sürümü yaz; pubspec o değere CI'da ulaşır. Bugün `1.1.5` yazılı (pubspec
`1.1.4+7`), yani not bir sonraki yayınla görünür hale gelecek.

⚠️ **`onemli: false` kullan** yama sürümlerinde — iki satırlık düzeltme için
kullanıcının önüne modal koymak, üçüncü seferde kapatılan bir şeye dönerdi.
Notu yine yazılır, yalnızca otomatik açılmaz (Ayarlar'dan görünür).

### Gösterim kuralları (hepsi test edilmiş)

| Durum | Davranış |
|---|---|
| İlk kurulum | Gösterilmez — yeni kullanıcı tanıtım turunu görüyor |
| Aynı sürüm 2. açılış | Gösterilmez |
| 1.0 → 1.3 atlandı | 1.1, 1.2, 1.3 **birikir**, hepsi gösterilir |
| Çalışan sürümün notu yazılmamış | Hiçbir şey gösterilmez (yanlış bilgi vermek yerine sus) |
| Hiçbiri `onemli` değil | Otomatik açılmaz |

### Ana özellikler tanıtım turuna

`onemli` bir özellik uygulamanın ana yüzeylerinden birini değiştiriyorsa
tura adım ekle (`onboarding_screen.dart` → `_adimlariKur`). Bu turda
**bildirim merkezi** adımı eklendi (`rozet: 'YENİ'`) — yeni kullanıcı
yalnızca eski sürümde var olanları öğrenip en yenisini kaçırmamalı.

⚠️ Yeni `TourTarget` eklersen onu bir ekranda `TourAnchor` ile
**işaretlemelisin** — `onboarding_tour_test` işaretlenmemiş hedefi yakalar.

### Yan düzeltme: Ayarlar'daki sürüm bayattı

"sandık — sürüm 1.0.0" yazıyordu (gerçek 1.1.4). Elle yazılan sabit
fastlane bump'ıyla ayrışmıştı; artık `package_info_plus` ile kurulu sürüm
okunuyor.

**Yeni bağımlılık:** `package_info_plus: ^8.0.0`.

---

## 🔴 DÜZELTME: altın ayarı yanlış eşlendi — alarm ERKEN tetiklendi (2026-09-15, 2. tur)

**Kullanıcı bildirdi:** "eşik 6270 idi ama gram altın 6700 oldu diye bildirim
geldi; varlık ekranında o değere gelmediğini gördüm."

**Haklıydı — hata bendeydi.** İlk truncgil düzeltmesinde `ALTIN_GRAM` → `GRA`
eşlemesi yapılmıştı. `GRA`'nın adı `GRAMALTIN` ama içeriği **24 ayar has**
altındır (`HAS`/`GRAMHASALTIN` ile arasında yalnızca %0,5 fark var).
Uygulamanın `ALTIN_GRAM`'ı ise **22 ayar**: `asset_categories.dart` onu
'22 Ayar Gram Altın' diye adlandırıyor, `_goldLabel` 'Gram Altın (22K)'
yazıyor ve `_goldWeights` ağırlıkları 22 ayar cinsinden.

Sonuç: sunucu %8 yüksek fiyat (6.710) okudu, kullanıcı ekranda 6.277 gördü,
6.270 hedefli alarm erken tetiklendi.

**Doğru anahtar `YIA`** (`22AYARBILEZIK`). Ada değil ÖLÇÜYE bakılarak
bulundu — çapraz doğrulama (canlı veri 2026-09-15 17:42):

| Sembol | truncgil | ÷ ağırlık = gram eşdeğeri | `YIA` farkı |
|---|---|---|---|
| Çeyrek | 10.723,78 | 6.127,87 | %+0,25 |
| Yarım | 21.380,54 | 6.108,73 | %−0,06 |
| Cumhuriyet | 44.436 | 6.157,98 | %+0,74 |
| Ata / Reşat | 44.235,61 | 6.130,21 | %+0,29 |
| **`YIA`** | **6.112,56** | — | — |
| `GRA` | 6.687,88 | — | **%+8,4** ✗ |

Ailenin tamamı 22 ayar kote edildiği için tek tutarlı seçim `YIA`.

**Regresyon testi eklendi** (`price_alert_test.ts`): çeyrek ve yarım altının
gram eşdeğeri, `ALTIN_GRAM` fiyatıyla %2 içinde uyuşmalı. `GRA`'ya geri
çevrilerek testin gerçekten kırıldığı doğrulandı. Artık bu hata sessizce
geçemez.

> **Ders:** truncgil anahtarının ADI ayarı söylemiyor ('GRAMALTIN' 22 ayar
> sanmaya davet ediyor). Doğru yöntem, aynı ailedeki başka bir üründen GRAM
> EŞDEĞERİ hesaplayıp karşılaştırmak.

**Senin yapacağın:**
1. Actions → Supabase deploy → `functions=check-price-alerts`, `migrations=false`
2. Uygulamayı yeniden derle (istemci tarafı da aynı hatayı taşıyordu)
3. ⚠️ **Mevcut alarmlarını gözden geçir** — 6.270 gibi hedefler 22 ayar
   ölçeğinde doğru; sunucu artık aynı ölçekte okuyacak, yeniden kurman
   gerekmiyor. Ama önceki turda ERKEN tetiklenip sönen alarm varsa
   (`triggered_at` dolu) onu yeniden kurman gerekir.

---

## 🔔 YENİ: Fiyat alarmları bildirim listesinde + tıklayınca varlığa gider (2026-09-15)

**Kullanıcı isteği.** İki parça vardı, ikisi de yapıldı.

### 1. Bildirime tıklanınca varlık ekranı, GÜNLÜK sekmesinde açılıyor

Önceki davranış bilinçliydi (kod yorumunda gerekçesiyle duruyordu): alarm
bildirimi ana ekranda bırakılıyordu çünkü "kullanıcı fiyatı öğrenmek için
geliyor, alarm listesini yönetmek için değil". Gerekçenin ilk yarısı doğru,
çıkarımı yanlıştı — doğru varış yeri alarm listesi değil ama ana ekran da
değil, alarmın konusu olan **varlık**. Karar değiştirildi, eski gerekçe
kod yorumunda korunuyor.

⚠️ **Sembol → varlık eşlemesi:** alarm payload'ı `asset_id` TAŞIMAZ
(`price_alerts` sembol üstünden kurulur, sunucu hangi lot'tan geldiğini
bilmez). Eşleme istemcide `alarmSembolu()` ile yapılır — alarm kurarken
hangi kural uygulandıysa aynısı tersine çevrilir. İki yönün AYNI fonksiyonu
kullanması şart; ayrışırsa alarm kurulabilen ama bildirimi açılamayan bir
varlık ortaya çıkar.

### 2. Alarmlar artık çan sayfasında görünüyor (0065)

`signal_notifications`'a **sadece** `analyze-signals` yazıyordu; fiyat
alarmı tetiklendiğinde push gidiyor ama uygulama içinde iz kalmıyordu.
Push'u kaçıran kullanıcı için "alarm kurmuştum, çalıştı mı?" sorusunun
cevabı yoktu.

**Ayrı tablo** (`price_alert_notifications`), çünkü `SignalAlert` teknik
sinyale özgü (`buy_count`, `sell_count`, `confidence`) ve alarmda hiçbirinin
karşılığı yok. Birleştirme istemcide, zaman sırasına göre (`bildirimAkisi`).

Kayıt push'un sonucundan **bağımsız** yazılır: bildirim izni kapalı ya da
token bayat olsa bile alarmın çalıştığı uygulamada görünmeli.

**Senin yapacağın — İKİ adım:**

1. Actions → Supabase deploy → `migrations=true`, `functions=check-price-alerts`
2. Uygulamayı yeniden derle (istemci tarafı)

Doğrulama: bir alarmı tetikle → çan rozetinde sayı artmalı, sayfada "ALARM"
rozetli satır çıkmalı, satıra dokununca varlık GÜNLÜK sekmesinde açılmalı.

> `price_alert_notifications` tablosunda istemcinin **INSERT yetkisi yok**
> (bilinçli): satırı yalnızca edge function yazar. Kullanıcının kendi adına
> sahte "alarm tetiklendi" kaydı yazabilmesi için sebep yok.

Testler: `bildirim_akisi_test.dart` (7 test — sıralama, tür ayrımı, kararlı
sıra), tam paket 2165 test yeşil.

---

## ✅ KAPANDI: truncgil v4 API'si değişti — fiyat alarmları ölüydü (2026-09-15)

**Teşhis tamamlandı.** `net._http_response` okundu: **401/503/500 YOK,
hepsi 200.** Yani yetki zinciri (gateway JWT + cron secret + FCM secret)
baştan sona SAĞLAM — aranan arıza orada değildi.

> **✅ CANLIDA DOĞRULANDI (2026-09-15 14:00):**
> ```json
> {"ok":true,"checked":1,"priced":1,"triggered":1,"sent":2,
>  "skipped_quiet_hours":0,"dry_run":false}
> ```
> `priced:1` fiyatın çekildiğini, `sent:2` bildirimin GİTTİĞİNİ söyler.
> Düzeltme `c0e4cbb` ile main'e girdi ve deploy edildi.
>
> ⚠️ **Deploy tuzağı (bu turda yaşandı):** ilk deploy denemesi eski kodu
> dağıttı — düzeltme henüz commit EDİLMEMİŞTİ. Actions repodan checkout
> yapar; `main`'de olmayan kod deploy edilemez. Edge function düzeltmesi
> yaptıysan **önce commit + push, sonra Actions.**

### Arıza 1 — `check-price-alerts` her turda "Fiyat alinamadi." (GERÇEK ARIZA, düzeltildi)

30 dakikada bir, istisnasız: `{"ok":true,"reason":"Fiyat alinamadi.","sent":0}`.
Aktif alarm VAR (o dal geçilmiş), ama tek bir fiyat bile çekilemiyordu →
**fiyat alarmı özelliği tümüyle ölüydü.**

**Sebep:** `finans.truncgil.com/v4/today.json` yanıt biçimini değiştirmiş.
Canlı yanıtla doğrulandı (2026-09-15 16:37):

| | Kodun beklediği | API'nin döndürdüğü |
|---|---|---|
| Altın anahtarı | `'Gram Altın'`, `'Ata Altını'` | `'GRA'`, `'ATAALTIN'` |
| Alan adı | `'Alış'` / `'Satış'` | `'Buying'` / `'Selling'` |
| Sayı tipi | String `"5.412,37"` | Gerçek number `6710.67` |

Üçü birden değişince `data[key]` her sembolde `undefined` döndü, map boş
kaldı. **HTTP 200 olduğu için hiçbir yerde hata görünmedi** — 0054'ün
sessiz arıza deseninin aynısı, bu sefer veri katmanında.

**Düzeltildi:**
- `supabase/functions/_shared/live_prices.ts` — anahtarlar + `Buying`/`Selling` + number tipi
- `lib/services/price_service.dart` — **aynı hata istemcide de vardı**

> ⚠️ **İstemci tarafı ayrıca önemli:** uygulama altın fiyatlarını sessizce
> Yahoo `GC=F` + ons/gram çevrimi olan YEDEĞE düşürüyordu (`_goldWeights`).
> Yedek çalıştığı için belirti yoktu ama gösterilen sayı truncgil'inkiyle
> tutmuyordu. Alarm, uygulamada GÖRÜNEN sayı üzerinden tetiklenmeli —
> bu yüzden iki taraf birlikte düzeltildi ve `GOLD_KEYS` ↔
> `_truncgilGoldKeys` birebir aynı kalmalı.

Regresyon testi: `supabase/tests/price_alert_test.ts` — v4 biçimi için üç
yeni test, eski biçim uyumu korunuyor (17/17 geçiyor).

**Senin yapacağın:** Actions → Supabase deploy → `functions=check-price-alerts`.
İstemci tarafı bir sonraki uygulama derlemesiyle gider.

Doğrulama: deploy sonrası `select public.trigger_check_price_alerts();` →
birkaç saniye sonra `net._http_response`'ta artık `"Fiyat alinamadi."`
GÖRMEMELİSİN.

### Arıza 2 — `analyze-signals` `passed_threshold: 0` (muhtemelen NORMAL)

```json
{"slot":"hourly","users":1,"assets":12,"positions":5,"evaluated":5,
 "passed_threshold":0,"sent":0,"failed":0,
 "skipped_by_dedup":0,"skipped_by_frequency":0}
```

Zincir **kusursuz çalışıyor**: 5 pozisyon değerlendirildi, de-dup engeli
yok, sıklık engeli yok, hata yok. Hiçbir hisse eşiği geçmedi — yani
teknik analiz "bugün söyleyecek bir şey yok" dedi.

**Bu büyük olasılıkla arıza DEĞİL.** Ama "hiç sinyal gelmiyor" şikayeti
sürüyorsa eşik fazla yüksek olabilir; karar senin:

```sql
select asset_type, threshold, indicators, signals_enabled, frequency,
       window_start, window_end, notify_hours, last_notified_at
  from signal_preferences where user_id = auth.uid();
```

`threshold` değerini düşürüp bir tur bekleyerek sınayabilirsin.

### Bu turda ayrıca: canlı etkinlik push'u ÇALIŞIYOR

`{"sent":9,"removed":0,"total":9}` — 5 dakikada bir, düzenli. Yani
FCM/APNs boru hattı ayakta. "Hiçbiri çalışmıyor" hissinin kaynağı
büyük ihtimalle Arıza 1 (alarmlar) + Arıza 2 (sinyal eşiği) birleşimi.

---

## 🔔 AÇIK: "Push'ların hiçbiri çalışmıyor" teşhisi (2026-09-15)

**Durum:** Kod zincirinin tamamı okundu; **yapısal bir arıza bulunamadı.**
İstemci kaydı, FCM gönderimi, cron header deseni, alıcı filtreleri ve
zamanlamalar tutarlı. Yani arıza koddaysa bile bu turda görünmüyor —
**canlı veriden okunması gerekiyor.** Aşağıdaki sıra onu söyler.

Bu turda kapatılan şey **teşhis körlüğüydü** (aşağıda §B).

### A. Önce şunu koş — hangi halkanın koptuğunu SÖYLER

SQL Editor'da, sırayla:

```sql
-- 1) Cron'lar kurulu ve koşuyor mu? (0064 sonrası hepsi görünür)
select jobname, schedule, active from cron.job order by jobname;

-- 2) Her job en son ne zaman ve nasıl bitti?
select coalesce(j.jobname,'(silinmiş #'||d.jobid||')') as job,
       d.status, d.start_time, left(d.return_message,200) as mesaj
  from cron.job_run_details d
  left join cron.job j on j.jobid = d.jobid
 order by d.start_time desc limit 40;

-- 3) Edge function GERÇEKTE ne döndü? (401=yetki, 503=secret yok, 5xx=içeride hata)
select id, status_code, left(content,300) as govde, created
  from net._http_response order by created desc limit 40;

-- 4) Alıcı var mı? Bu sorgu 0 dönerse HİÇBİR push gidemez.
select platform, count(*) from user_push_tokens group by platform;
```

**Okuma kılavuzu — kod bu üç durumu farklı döndürür, karıştırma:**

| Gördüğün | Anlamı | Yapılacak |
|---|---|---|
| `user_push_tokens` **boş** | Zincirin sunucu tarafı sağlam olsa bile gidecek cihaz yok. En olası sebep bu. | Uygulamada Ayarlar → **Push Teşhisi** → "4. CİHAZ TOKEN'I" bölümü; izin/APNs/FCM ayrımını orada oku. |
| HTTP **401** | Gateway JWT'si ya da `x-cron-secret` uyuşmuyor | `cron_gateway_jwt` + ilgili `*_cron_secret` Vault ↔ function secret eşitliği |
| HTTP **503** `cron_secret_missing` | Function secret'ı hiç tanımlı değil | `supabase secrets set <AD>` |
| HTTP **500** `FCM secret'ları eksik` | `FCM_PROJECT_ID` / `FCM_SERVICE_ACCOUNT_JSON` yok | Secret'ları gir (README: analyze-signals) |
| HTTP **200** ama `"sent":0` | Yetki TAMAM; gönderimi bir **iş kuralı** durdurdu | Aşağıdaki §C — gövdedeki sayaçlar sebebi söyler |

⚠️ **`200 {"sent":0}` bir arıza DEĞİLDİR** — çoğu zaman doğru davranıştır
(piyasa kapalı, eşiği geçen hareket yok, de-dup). "Push gelmiyor"u buna
bakarak teşhis etmek, olmayan bir hatayı kovalamak olur.

### B. Bu turda düzeltilen: teşhis ekranı beş cron'u HİÇ göstermiyordu

`push_cron_jobs()` `0021`'den beri `where jobname like 'analyze-signals%'`
filtresi taşıyordu. Sonradan eklenen yedi cron (brifing, haftalık özet,
fiyat alarmı, takvim, enflasyon, canlı etkinlik, TEFAS) ekranda **hiç
görünmüyordu** — "hangi iş çalışmıyor?" sorusu tam da o ekrandan
okunamıyordu. `push_cron_runs` `0022`'de açılmıştı, `push_cron_jobs` geride
kalmıştı.

`0064_push_diagnostics_all_jobs.sql`: filtre kaldırıldı, her job'a
`son_calisma` + `son_durum` eklendi. Ekran artık **kurulu ama hiç koşmamış**
job'u kırmızıyla ayrı bir teşhis olarak söylüyor — `0054`'ün sessiz
arızasının (job aktif görünüyor, gövdesi hiç koşmamış) belirtisi tam buydu
ve `_runs.isEmpty` onu yakalayamıyordu (liste `live-activity` koşularıyla
dolu).

**Deploy:** Actions → Supabase deploy → `migrations=true`, `functions=none`.

> ⚠️ **`0064`'ü SQL Editor'dan elle koştuysan ve şu hatayı aldıysan:**
>
> ```
> ERROR: 42P13: cannot change return type of existing function
> DETAIL: Row type defined by OUT parameters is different.
> HINT: Use DROP FUNCTION push_cron_jobs() first.
> ```
>
> **Bu beklenen bir hataydı ve dosya düzeltildi** (2026-09-15). Sebebi:
> Postgres `create or replace` ile bir fonksiyonun **dönüş tipini**
> değiştirmeye izin vermez. `returns table (...)` sütunları OUT parametresi
> sayılır — `son_calisma` + `son_durum` eklemek dönüş tipini değiştirmektir.
> `0021`/`0022`'de yalnızca gövde değiştiği için bu tuzak o turlarda çıkmamıştı.
>
> Migration'a `drop function if exists public.push_cron_jobs();` eklendi.
> **Repodaki güncel `0064`'ü yeniden çek ve tekrar koş** — başka bir şey
> yapman gerekmiyor.
>
> İki nokta, ileride aynı deseni yazarsan:
> - `if exists` şart — taze yığında (CI, `supabase start`) fonksiyon henüz
>   yoktur, çıplak `drop` orada migration'ı kırar.
> - **`drop` GRANT'ları da götürür.** `0064` içindeki `grant execute ... to
>   authenticated` satırı bu yüzden var; silinirse teşhis ekranı
>   "Yetkisiz" der ve bu sefer aracın kendisi kırılır.

### C. `200` ama `sent:0` ise — sebebi sayaçlar söyler

`analyze-signals` kuru koşusu gönderim yapmadan hangi kapının kapattığını
döndürür:

```sql
select public.trigger_analyze_signals('hourly');
-- birkaç saniye sonra:
select left(content,600) from net._http_response order by created desc limit 1;
```

| Sayaç >0 ise | Gönderim neden durdu |
|---|---|
| `skipped_by_dedup` | Aynı sinyal zaten gönderilmiş. Sıfırlamak için: Push Teşhisi → "De-dup sıfırla" |
| `skipped_by_frequency` | Kullanıcının seçtiği sıklık/pencere henüz izin vermiyor |
| `closed_or_deleted_lots` | Pozisyon satılmış/silinmiş — **doğru** davranış |
| `passed_threshold: 0` | Hiçbir hareket eşiği geçmedi — piyasa sakin, arıza değil |
| `passed_threshold > 0` ama `sent: 0` | **Gerçek arıza** — `failed` ve `errors` alanlarına bak |

---

## 🚨 ÖNCE BU: 2026-09-13 güvenlik denetimi sonrası (kod tarafı yapıldı, deploy sende)

Kod değişiklikleri `main`'e merge edildi (2026-09-14, `95b49d9`). Aşağıdakiler
senin elinden geçmeden **canlıda etkili olmaz** ve bazıları için kod tarafı
artık eski davranışa dönmez (fail-closed).

> **✅ 2026-09-14 11:14 — migration ve fonksiyon dağıtımı YAPILDI.**
> Aşağıdaki tablodaki #6, #7, #11, #13, #14, #17 satırlarının deploy ayağı
> kapandı; #19 (GitHub secret'ları) tamamlandı.
>
> - 3 secret girildi: `SUPABASE_ACCESS_TOKEN`, `SUPABASE_PROJECT_REF`
>   (`ybdbzouzhzwthjgwlbmk` — gizli değil, proje URL'sinin parçası),
>   `SUPABASE_DB_PASSWORD` (sıfırlandı).
> - **Migration defteri onarıldı:** 0050–0060 SQL Editor'dan elle koşulduğu
>   için `supabase_migrations` deftere yazılmamıştı; CLI hepsini
>   "uygulanmamış" görüyordu. `migration repair` ile işaretlendi →
>   `db push --dry-run` artık "Remote database is up to date" diyor.
>   Workflow'a bunun için `repair` input'u eklendi (`a89e6be`).
> - **11 edge function'ın hepsi yeniden dağıtıldı** — `push-live-activity`
>   dahil (hiç dağıtılmamış olduğundan şüphelenilen oydu).
>
> **✅ 2026-09-14 (akşam) — `0061` ve `0062` koşuldu, `analyze-signals`
> yeniden dağıtıldı.** Satır 22 ve 23 TAMAMEN kapandı; sunucu tarafında
> bekleyen migration ya da fonksiyon dağıtımı kalmadı.
>
> Kalan işler secret rotasyonları (#1, #3; #5 tuz 2026-09-14 set edildi), sosyal giriş sağlayıcı
> ayarları (#15, #16) ve cihaz testleri (#12, #18).

| # | İş | Neden | Nasıl |
|---|---|---|---|
| 16 | 🔺 **ÖNCELİKLİ (yasin 2026-11-27: "öncelikli ekle")** — ⏸️ ertelendi (2026-09-14); kayıt hunisinde Google düğmesi bu yüzden görünmüyor (iki secret girilmedi) — Google ile giriş; Android SHA-1 adımı yapılamadı. **2026-09-27: adım adım devir belgesi → [`docs/GOOGLE_GIRIS_KURULUM.md`](docs/GOOGLE_GIRIS_KURULUM.md)** (ilk AAB Play'e yüklenince başlar; aşağıdaki (d) maddesinin "elle" kararı orada gerekçesiyle değişti) | Kod hazır; düğme `GOOGLE_WEB_CLIENT_ID` derlemeye verilmeden **görünmez** — bu bilinçli: Android istemcisi (SHA-1'ler: debug + upload + **Play App Signing**) kurulmadan secret girilirse iOS'ta çalışıp Android'de `DEVELOPER_ERROR` verir. Sıra: önce (a)'daki üç istemci, sonra secret'lar. | (a) Google Cloud Console → APIs & Services → Credentials: **Web** istemci (Supabase için), **Android** istemci (paket `com.sandik.app` + release ve debug SHA-1), **iOS** istemci (bundle `com.sandik.app`). (b) Supabase → Providers → **Google**: Enable, Web client ID + secret; "Authorized Client IDs"e Web + Android + iOS ID'lerini virgülle ekle (aksi hâlde `aud` uyuşmaz, 400). (c) Build: `--dart-define=GOOGLE_WEB_CLIENT_ID=<web>.apps.googleusercontent.com --dart-define=GOOGLE_IOS_CLIENT_ID=<ios>.apps.googleusercontent.com`. **CI tarafı hazır (2026-09-14):** `android-release.yml`, `ios-testflight.yml` ve `mobsf-scan.yml` bu iki define'ı `GOOGLE_WEB_CLIENT_ID` / `GOOGLE_IOS_CLIENT_ID` **GitHub secret'larından** okuyor — senin tek işin iki secret'ı girmek; girilmezse define boş kalır ve düğme görünmez, build kırılmaz. Kimlikleri üretince değerleri Claude'a ver: `gh secret set GOOGLE_WEB_CLIENT_ID` / `GOOGLE_IOS_CLIENT_ID` adımını o koşar (Google Cloud Console adımı senin hesabını ister, CLI'dan yolu yok). (d) iOS `Info.plist` → `CFBundleURLTypes`'a iOS istemcinin **ters** ID'sini (`com.googleusercontent.apps.<id>`) yeni bir dict olarak ekle; repoya kimlik yazmamak için bu adım elle. (e) Android: `google-services.json` zaten CI secret'ından geliyor; ek adım yok. |
| 24 | ✅ **KAPANDI (2026-09-19 23:34 TR)** — function secret'ı sen CLI ile, Vault kaydını SQL Editor'da yazdın; `trigger_observe_tefas_nav()` → `200 {"checked":13,"sightings":13}`, `tefas_nav_gozlem` 13 satır. Cron iş günü 06:00–21:30 TR yarım saatte bir. Uygulamada GÜNLÜK sekmesinde fon basamağı Pazartesi'den itibaren gerçek görülme saatine düşer. — *Aynı gün sabahki durum:* `TEFAS_NAV_CRON_SECRET` function secret'ı YOK, Vault'ta `tefas_nav_cron_secret` YOK, `tefas_nav_gozlem` 0 satır. 0063 ve fonksiyon dağıtıldı, cron `observe-tefas-nav` aktif ama her tur boşa dönüyor (503/Vault hatası). Kalan yalnızca aşağıdaki (2) adımı: `openssl rand -hex 32` → `supabase secrets set TEFAS_NAV_CRON_SECRET=<değer>` + SQL Editor `select vault.create_secret('<aynı değer>', 'tefas_nav_cron_secret');` → doğrulama (4). Claude bunu yapamıyor: otomatik mod secret yazımını reddediyor (2026-09-19). Rapor için Actions → Supabase deploy → `secrets_list=true` ve `sql` girdisi artık var. — Eski başlık: `0000_base_schema.sql`'i deftere İŞARETLE (koşturma), sonra `0063` + `observe-tefas-nav` (2026-09-14) | (a) `0000` taban tabloların (profiles, assets, snapshots, davet, push token, disclaimer, db_logs) migration'ı — 3.16 duman testi ve CI'daki yerel Supabase yığını için. Canlıda bu tablolar zaten var; dosya idempotent (koşsa da hiçbir şeyi değiştirmez) ama CLI onu "0007'den önce eklenmiş" görür ve `db push` `--include-all` ister. **Doğru yol deftere işaretlemek.** (b) `0063_tefas_nav_gozlem.sql`: `tefas_nav_gozlem` + `tefas_nav_tur` tabloları, `observe-tefas-nav` cron'u (iş günü */30 03-18 UTC), temizlik cron'u. (c) `observe-tefas-nav` edge function'ı + secret'ı; secret yoksa fonksiyon 503 (fail-closed), migration'ın tetikleyicisi Vault'ta `tefas_nav_cron_secret` bulamazsa hata basar. Gözlem gelmeden uygulama eskisi gibi 10:00 çapasını kullanır — kırılma yok, yalnızca iyileşme bekler. | **Sıra:** (1) Actions → Supabase deploy → `repair = 0000` (`migration repair --status applied 0000`), `dry_run=true` ile "up to date + 0063 pending" gör. (2) `openssl rand -hex 32` → `supabase secrets set TEFAS_NAV_CRON_SECRET=<değer>` ve SQL Editor'da `select vault.create_secret('<aynı değer>', 'tefas_nav_cron_secret');` (Vault ÖNCE: 0063'ün tetikleyicisi ilk koşuda arayacak). (3) `db push` (0063) + `functions deploy observe-tefas-nav`. (4) Doğrula: `select public.trigger_observe_tefas_nav();` → `net._http_response`'ta `200 {"ok":true,"checked":N,...}`; ertesi iş günü `select * from tefas_nav_gozlem order by ilk_gorulme desc limit 5;` dolu olmalı. Uygulamada GÜNLÜK sekmesinde fon basamağı artık sabah görülen saate düşer. |
| 20 | ✅ **YAPILDI (2026-09-14 16:11)** — `0054` gerçekten uygulandı; 7 cron tetikleyicisi yeni desende | **Canlıda ölçüldü (2026-09-14).** `supabase migration list` `0054`'ü "uygulanmış" gösteriyor **ama gövdesi hiç çalışmamış**: `cron_headers` / `cron_gateway_jwt` / `cron_secret_of` fonksiyonları veritabanında YOK ve yedi tetikleyicinin yedisi de hâlâ eski deseni taşıyor (`Authorization: Bearer <cron_secret>`). Defter `migration repair` ile elle işaretlenmiş olmalı. Sonuç: her cron çağrısı gateway'de **401 UNAUTHORIZED_INVALID_JWT_FORMAT** alıyor — yani `0054`'ün önlemek için yazıldığı sessiz arıza **hâlâ sürüyor**. `net._http_response` kanıtı: id 5023 → 401, id 5021/5022 → 503 `cron_secret_missing`. Vault tarafı SAĞLAM (`cron_gateway_jwt` var, 219 karakter, JWT formatında ✓) ve `EVDS_API_KEY` de girilmiş ✓ — eksik olan yalnızca migration gövdesi. | **Nasıl düzeltildi:** `migration repair --status reverted 0054` ile defter kaydı geri alındı, sonra `db push --include-all`. ⚠️ `--include-all` TEK BAŞINA yetmez — o yalnızca defterde HİÇ bulunmayan sürümleri kapsar, `applied` işaretli olanı atlar (denendi: "up to date" dedi). Sıra: önce `unrepair`, sonra `include_all`. İkisi de Actions → Supabase deploy input'u olarak var. Kalan doğrulama: SQL Editor'da yedi tetikleyicinin `cron_headers` kullandığını gör ve `select public.trigger_fetch_inflation();` ile TÜFE'yi doldur (`select count(*) from inflation_index;` → 24 satır). |
| 21 | ✅ **YAPILDI (2026-09-14)** — TÜFE canlıda çalışıyor; yeni baz yılına geçildi | TÜİK Ocak 2026'da baz yılını `2003=100` → `2025=100` çevirmiş ve eski `TP.FG.J0` serisi orada sona ermişti. Yeni kod EVDS3 kataloğundan **okundu** (tahmin edilmedi): kategori 2005 → grup `bie_tukfiy2025` → **`TP.TUKFIY2025.GENEL`** (01-2005 … 08-2026). Tablo temizlenip yeni bazla dolduruldu: **24 satır, Eylül 2024 – Ağustos 2026**. Aynı turda EVDS adres değişimi (`evds2`→`evds3`, HTML dönüyordu) ve path-style parametre biçimi de düzeltildi. | **Doğrulandı:** yıllık %31,51 ve aylık %1,84 — ikisi de TÜİK'in açıkladığı rakamla birebir. 6 aylık %13,08. Uygulamada Özet → **1A / 6A / 1Y**'de "Reel getiri" kartı görünür (istemci önbelleği 12 saat; uygulamayı yeniden başlat). Bundan sonrası otomatik: cron her ayın 3'ü TR 10:05'te çeker. |
| 22 | ✅ **YAPILDI (2026-09-14)** — `0061_percentile_median.sql` koşuldu | Ana ekrandaki yüzdelik şeridi artık "Getiri sıralaması · medyandan X puan önde/geride" satırını taşıyabilir; `get_percentile_bucket` iki sütun daha dönüyor (`median_roi_pct`, `my_roi_pct`). Havuz, k_min=8 ve Sybil kapısı (0059) aynen. | **Kalan doğrulama (isteğe bağlı):** SQL Editor'da `select * from get_percentile_bucket(30);` → dört sütun. ⚠️ Satırın EKRANDA görünmesi ayrı bir şeye bağlı: havuzda son 24 saatte ≥8 kişi olmalı (k-anonimlik). Tek kullanıcıyla test ederken şerit "Yakında" der — bu doğru davranıştır, migration eksikliği değil. |
| 23 | ✅ **KAPANDI (2026-09-14)** — `0062` koşuldu + `analyze-signals` yeniden dağıtıldı | Sinyal de-dup hafızası lot id'sinden pozisyon anahtarına (`pos:<tür>|<TICKER>`) taşındı; temsilci lot yumuşak silinince gelen fazladan bildirim bitti. Migration kendi sonucunu doğruladı (`raise exception` — hatasız geçtiyse lot anahtarlı satır kalmamıştır). Fonksiyon ayağı Actions → Supabase deploy (`functions deploy analyze-signals`) ile kapandı. | Bekleyen iş YOK. İstersen davranışı görmek için kuru koşu: `analyze-signals` `{"dry_run":true}` → yanıttaki `closed_or_deleted_lots` satılan/silinen yüzünden elenen alım lot'u sayısıdır. |
| 1 | ✅ **YAPILDI (2026-09-14 20:19)** — `daily_brief_cron_secret` döndürüldü | Eski değer `tmp/update_daily_brief_vault.sql` içinde git'e commit'lenmişti (`61a74dc`) ve repo **PUBLIC**; dosya `b140bf3`'te silindi ama geçmişte ve altı uzak dalda (origin/main + 5 `claude/*`) duruyor. Rotasyon yapıldığı için sızan string artık ÖLÜ. | Yeni değer `openssl rand -hex 32` ile üretildi, `supabase secrets set DAILY_BRIEF_CRON_SECRET` + Vault `update_secret` ile İKİ yere yazıldı. **Doğrulandı:** `trigger_daily_brief()` → `200 {"ok":true,"reason":"Brifing icin hisse yok.","sent":0}` — `sent:0` gece yarısı BIST kapalıyken beklenen; yetki kapısının geçildiği `200`'den okunur. ⚠️ Geçmiş temizliği (#2) hâlâ AÇIK ama artık hijyen, acil değil. |
| 2 | **Git geçmişini temizle** (isteğe bağlı ama önerilir) | Repo klonlanmış/fork'lanmışsa eski secret oradan okunabilir; rotasyon yapıldıysa zararsız ama temiz olsun. | `git filter-repo --path tmp/update_daily_brief_vault.sql --invert-paths` + force push; tüm klonlar yeniden çekmeli. |
| 3 | ✅ **YAPILDI (2026-09-14 20:14)** — `LIVE_ACTIVITY_CRON_SECRET` rastgele değerle set edildi, Vault eşitlendi | `push-live-activity` artık `x-cron-secret` doğruluyor. Vault'taki eski 219 karakterlik service_role JWT'si rastgele bir secret'la DEĞİŞTİRİLDİ (JWT'yi function secret'ı olarak kopyalamak tek sızıntıda tüm DB'yi açardı). | **Canlıda doğrulandı:** `trigger_live_activity_push()` → `200 {"sent":5,"removed":1,"total":6}`. Teşhis sırası kayda değer: önce `503 cron_secret_missing` (function secret yok) → `401 Yetkisiz cron cagrisi` (secret var, Vault eşleşmiyor) → `200`. Üç kod üç ayrı eksiği gösterir, karıştırma. |
| 4 | ✅ **YAPILDI (2026-09-14 20:26)** — YEDİ cron secret'ının hepsi canlıda doğrulandı | Fonksiyonlar fail-closed (`cronSecretZorunlu`): secret yoksa 503, Vault ile eşleşmiyorsa 401. Yedi tetikleyicinin yedisi de `200` döndü. `daily_brief` ve `live_activity` bu turda ROTASYONLA, `weekly_summary`+`inflation_fetch` AYRIŞTIRILARAK, `analyze_signals`+`calendar_nudge`+`price_alerts` olduğu gibi doğrulandı. | ⚠️ **Çağrı tuzağı:** `trigger_analyze_signals` parametre alır — `select public.trigger_analyze_signals('hourly');` (geçerli slot'lar: `morning`, `afternoon`, `hourly`). Argümansız çağrı `42883 function does not exist` der; bu YETKİ ya da EKSİKLİK değil, imza uyuşmazlığıdır. Diğer altısı parametresizdir. |
| 5 | ✅ **YAPILDI (2026-09-14)** — `DELETION_HASH_SALT` set edildi; hesap silme akışı canlıda açık | Varsayılan tuz kaldırıldı; set değilse hesap silme 503 dönüyordu. Bir daha DEĞİŞTİRME (eski log kayıtlarıyla eşleşme bozulur). | `supabase secrets set DELETION_HASH_SALT=$(openssl rand -hex 32)` — bir kez set et, bir daha DEĞİŞTİRME (eski log kayıtlarıyla eşleşme bozulur). |
| 6 | **8 edge function'ı yeniden deploy et** | analyze-signals, calendar-nudge, check-price-alerts, daily-brief, fetch-inflation, weekly-summary, push-live-activity, send-partner-invite-push, delete-account (`_shared/cron_auth.ts` yeni). | `supabase functions deploy <ad>` — cron olanlarda da gateway JWT doğrulaması AÇIK kalır (0054 deseni: Authorization'da service_role JWT, `x-cron-secret`'ta secret). |
| 7 | **`0055_is_push_admin_grant.sql`'i koş** | Ayarlar'daki "Push Teşhisi" tile'ı artık `is_push_admin()` RPC'sine bakıyor; GRANT yoksa tile admin'e de görünmez (fonksiyon hata → false). | `supabase db push` ya da SQL Editor. |
| 11 | **`0056_force_rls_and_db_logs_retention.sql`'i koş** | Tüm kullanıcı tablolarında FORCE RLS + db_logs 30 gün saklama cron'u. | `supabase db push` ya da SQL Editor. |
| 13 | **`0057_quiet_hours.sql`'i koş + 4 fonksiyonu yeniden deploy et** | Sessiz saatler: `profiles.quiet_start/quiet_end`; daily-brief, weekly-summary, calendar-nudge, check-price-alerts bunu okuyor. Migration koşulmadan ayar sunucuda 'kolon yok' hatası verir (istemci kapalı gösterir, kırılmaz). | `supabase db push`; `supabase functions deploy daily-brief weekly-summary calendar-nudge check-price-alerts`. |
| 12 | **Biyometrik kilidi cihazda dene** | `local_auth` platform tarafı (FragmentActivity, USE_BIOMETRIC, NSFaceIDUsageDescription) kodda ama gerçek cihazda hiç koşmadı. | Ayarlar → Hesap → Biyometrik kilit'i aç, uygulamayı 30 sn arkaya al, geri dön: kilit ekranı gelmeli. |
| 8 | **Yerel release build için `android/key.properties`** | `key.properties` yoksa release build artık KIRILIR (eskiden debug anahtarıyla sessizce imzalıyordu). | §4 keystore adımları. CI (`android-release.yml`) zaten secret'tan yazıyor, etkilenmez. |
| 10 | **GoTrue rate limit'lerini sabitle** (M12) | Login ve OTP doğrulamada uygulama düzeyi throttle yok; istemci sayacı güvenlik sınırı sayılmaz (S1 dersi). Koruma Supabase Auth'un kendi limitleri. | Dashboard → Authentication → Rate Limits: "Token verifications" ve "Sign-ins/sign-ups" değerlerini gözden geçir, bilinçli bir değere çek ve buraya not düş. |
| 9 | ~~Sybil / k=8 kararı~~ → **`0059_leaderboard_sybil_eligibility.sql`'i koş** (M1) | Yarış ve Paywall kalıyor (karar 2026-09-14). Havuza girmek artık zaman ister: hesap ≥7 gün, son 30 günde ≥5 farklı gün snapshot, ≥2 varlık türü. 7 sahte hesap dakikada değil, bir haftalık düzenli kullanımla kurulabilir. k_min=8 aynen. | `supabase db push`. Yan etki: yeni kullanıcı ilk 7 gün yüzdelik şeridinde "Yakında" görür — beklenen. |
| 14 | **`0058_drop_mevduat_type.sql`'i koş + `delete-account`'u yeniden deploy et** | Vadeli mevduat kaldırıldı; eski `type='mevduat'` satırları 'diger'e döner (silinmez). `delete-account` artık sosyal hesap için `{provider,id_token,nonce}` ile taze kimlik doğruluyor. | `supabase db push`; `supabase functions deploy delete-account`. |
| 15 | ✅ **YAPILDI (2026-09-14)** — Apple ile giriş: App ID yeteneği + Supabase provider açıldı | Kod hazır (`SocialAuthService`, entitlement eklendi). Kalan tek şey TestFlight'ta bir kez denemek (ilk girişte ad gelir, sonrakilerde gelmez — Apple davranışı). | (a) developer.apple.com → Identifiers → App ID `com.sandik.app` → **Sign In with Apple** yeteneğini aç, provisioning profile'ı yenile. (b) Supabase Dashboard → Authentication → Providers → **Apple**: Enable; "Client IDs" alanına `com.sandik.app` (native akışta Services ID gerekmez, secret key gerekmez). (c) TestFlight'ta dene: ilk girişte ad gelir, sonrakilerde gelmez — profil ilk seferde yazılır. |
| 17 | **`0060_push_admin_by_uuid.sql`'i koş + 8 fonksiyonu yeniden deploy et** | M9: admin yetkisi artık `push_admins` tablosunda (UUID). Migration bugünkü e-postandan bir kez tohumlar; tablo boş kalırsa uyarı basar → SQL Editor'da `insert into push_admins(user_id) values ('<senin uuid>')`. Fonksiyonlar: `redeem-invite-code` (IP sayacı, M7/M8), `accept-invite` (L13), 6 cron fonksiyonu (L4 CORS). | `supabase db push`; `supabase functions deploy redeem-invite-code accept-invite analyze-signals calendar-nudge check-price-alerts daily-brief fetch-inflation weekly-summary`. |
| 18 | **Oturum kasası geçişini cihazda dene** (M2) | Token artık Keychain/Keystore'da; ilk açılışta eski SharedPreferences oturumu taşınır. Beklenen: güncelleme sonrası yeniden giriş İSTENMEZ. | TestFlight/internal build'i mevcut oturumun üstüne kur, uygulamayı aç: doğrudan ana ekran gelmeli. |
| 19 | ✅ **YAPILDI (2026-09-14)** — Supabase dağıtımı için 3 GitHub secret'ı gir; artık migration/function deploy'unu Claude tetikliyor | Claude Code web ortamı Supabase API'sine erişemiyor (ağ politikası) ve kimlik bilgisi taşımıyor; `.github/workflows/supabase-deploy.yml` bu işi Actions'a taşır. Secret'lar girildikten sonra #7, #11, #13, #14, #17 satırlarındaki `supabase db push` / `functions deploy` adımlarını Actions → **Supabase deploy** → Run workflow ile (ya da Claude'a "deploy et" diyerek) koşturursun. | GitHub → Settings → Secrets and variables → Actions: `SUPABASE_ACCESS_TOKEN` (supabase.com → Account → Access Tokens), `SUPABASE_PROJECT_REF` (`https://<ref>.supabase.co` içindeki ref), `SUPABASE_DB_PASSWORD` (Project Settings → Database). İlk koşuyu `dry_run=true` ile yap; plan temizse gerçek koş. |

Tam bulgu listesi: `docs/DEGERLENDIRME_VE_YOL_HARITASI_2026_09.md` §3.
İlerleme: `docs/YOL_HARITASI_ILERLEME.md`.

---

## ✅ UYGULANDI: `0051_percentile_180d.sql` (2026-09-13)

180 günlük yüzdelik dilim kovası **canlıda açık** — doğrulandı
(2026-09-13, uzak veritabanına sorguyla):

| Yer | Durum |
|---|---|
| `user_roi_snapshots` CHECK | `ARRAY[7, 30, 180, 365]` ✅ |
| `get_percentile_bucket` | 180 allowlist'te ✅ |
| `get_top_gainers_allocation` | 180 allowlist'te ✅ |
| Yetkiler | `authenticated` + `service_role`; `anon`/`public` YOK ✅ |
| `search_path` | `public` sabitlenmiş, `SECURITY DEFINER` ✅ |

180 satırının gerçekten yazılabildiği de `rollback`'li bir deneme
insert'iyle doğrulandı — CHECK, RLS ve throttle trigger'ının hepsi
geçildi.

> **⚠️ Migration defteri GÜNCEL DEĞİL.** SQL Editor'den elle koşulduğu
> için `supabase_migrations` tablosuna kaydedilmedi: `supabase migration
> list` çıktısında `0050` ve `0051` için `remote` kolonu BOŞ görünüyor.
> Bir sonraki `supabase db push` ikisini yeniden koşmaya çalışır.
> **Zararsız** (ikisi de idempotent: `add column if not exists`,
> varlık kontrollü `DO` blokları, `CREATE OR REPLACE`) ama defteri
> düzeltmek temiz olur:
>
> ```bash
> supabase migration repair --status applied 0050 0051
> ```

**k-anonimlik değişmedi:** `k_min = 8` ve `n_max = 4` aynen korunuyor.
Yeni bir kova eklendi, eşik matematiğine dokunulmadı.

### Şerit neden HÂLÂ görünmüyor (ve bu neden normal)

Ölçüldü (2026-09-13): son 24 saatte havuzda **tek kullanıcı** var (sen).
Üç kovanın hepsi k=8'in altında, yani ana ekrandaki mevcut
`PercentileStrip` de görünmüyordur. Bu **doğru davranış** — KVKK
k-anonimliği. Tek kullanıcıyla test ederek şeridi göremezsin.

Ayrıca `period_days = 180` satırı henüz HİÇ yok: `_yukleDilim` yalnızca
**Performans → Özet → 6A** sekmesi açıldığında snapshot atıyor. Sekme bu
kodu taşıyan bir derlemede bir kez açılınca satır düşer.

```sql
-- Kova başına havuz durumu
select period_days,
       count(distinct user_id) as kisi_24s,
       case when count(distinct user_id) >= 8 then 'ACIK' else 'KAPALI' end
  from user_roi_snapshots
 where created_at >= now() - interval '24 hours'
 group by period_days order by period_days;
```

**Not:** `uploadRoiSnapshot` hatayı SESSİZCE yutuyor
(`leaderboard_service.dart` `catch (_)`). Migration'dan ÖNCE atılmış bir
180 insert'i CHECK'e takılıp iz bırakmadan kaybolurdu — artık takılmıyor,
ama bu sessizlik ileride benzer bir teşhiste yanıltabilir.

---

## 🎛️ İSTEĞE BAĞLI: `period_summary_enabled` bayrağı (2026-09-13)

Dönem Özeti (Performans → **Grafik | Özet** sekmesi) ve ana ekrandaki
"Bu hafta" kartı geldi. **Tamamen ücretsiz** — paywall'a bağlı değil.

**Elden yapılacak bir şey YOK.** Bayrak varsayılan olarak `true` doğuyor,
yani yeni sürüm çıktığı anda açık. Bu madde yalnızca bayrağın VAR
olduğunu bilmen için:

- Firebase Console → Remote Config → `period_summary_enabled`
- `false` çekersen **yalnızca ana ekran kartı** gizlenir; Performans
  ekranındaki Özet sekmesi kalır (kullanıcının bilinçli olarak girdiği
  bir yer, dikkat bütçesinden yemiyor).

Ölçüm: `period_summary_viewed` olayı (parametre `period`: `gunluk` |
`birHafta` | `birAy` | `altiAy` | `birYil`). **Faz 2 kararı buna
bağlı** — 1H sekmesi hiç açılmıyorsa haftalık push'un gönderilecek bir
karşılığı yok demektir.

Migration yok, vault sırrı yok, edge function yok. Faz 2 (haftalık push)
2026-09-14'te geldi — aşağıdaki maddeye bak.

---

## ✅ KAPANDI: `cron_gateway_jwt` — dört aylık sessiz arıza (2026-09-14)

**Doğrulandı:** Vault kaydı 09:07'de yazıldı; 11:10'daki
`trigger_daily_brief()` çağrısı **200** ve `{"sent":2}` döndürdü. Cron
bildirimleri akıyor. Aşağıdaki anlatı arızanın kaydı olarak duruyor.

> ### ⚠️ Teşhiste tuzak: "function cron_headers does not exist"
>
> SQL Editor'da `public.cron_headers(...)` çağırınca
> `42883: function does not exist` alırsın. **Bu eksiklik DEĞİL, yetki
> kısıtıdır.** `0054` üç yardımcıyı (`cron_gateway_jwt`, `cron_secret_of`,
> `cron_headers`) bilinçli olarak yalnızca `service_role`'e veriyor;
> Postgres, yetkin olmayan fonksiyonu "yok" diye bildirir. Editor'dan
> denemek için `set local role service_role;` ile rol değiştir.
>
> Fonksiyonların gerçekten var olduğunun kanıtı `trigger_*` çağrısının
> 200 dönmesidir — o fonksiyonlar `cron_headers`'ı içeriden çağırır.
>
> Aynı şekilde `net._http_response`'daki eski bir `401` satırı bugünkü
> durumu göstermez: **`created` sütununa bak**, Vault kaydının
> zamanından önceyse tarihî bir kayıttır.

### Ne oldu

Haftalık özeti canlı doğrularken dört aylık **sessiz** bir arıza bulundu:
`daily_brief_log` Mayıs 2026'dan beri BOŞ. Sabah brifingi hiç
gönderilmemişti. Sebep cron'da ya da fonksiyonda değil, **header'da**:

Supabase API gateway, isteği fonksiyona iletmeden önce `Authorization`
header'ını JWT olarak ayrıştırıyor. Tetikleyiciler oraya rastgele hex bir
cron secret koyuyordu; gateway bunu JWT sanıp isteği **fonksiyona hiç
ulaştırmadan** reddediyordu (`401 UNAUTHORIZED_INVALID_JWT_FORMAT`).

Fark edilmemesinin sebebi: her gösterge yeşildi. Cron kurulu ✓, koşu
başarılı ✓, fonksiyon logları boş (çünkü hiç çalışmadı), 401 yalnızca
`net._http_response` içinde.

Kod tarafı düzeltildi ve dağıtıldı (`0054` + `_shared/cron_auth.ts`):
`Authorization` artık service_role JWT'si taşıyor, cron secret'ı
`x-cron-secret` header'ına geçti.

### Senin yapacağın: Vault'a service_role JWT'sini yaz

Migration bunu yazamaz — service_role key'ini SQL içinden okuyamaz ve
repoya girmemeli.

1. **Dashboard → Settings → API → `service_role` (secret)** → kopyala
   *(`anon` DEĞİL — `service_role` olan, `eyJ...` ile başlayan uzun JWT)*
2. **SQL Editor**'de:

```sql
select vault.create_secret(
  '<service_role JWT>',
  'cron_gateway_jwt',
  'API gateway JWT dogrulamasini gecmek icin — cron tetikleyicileri'
);
```

3. Sonra migration'ı koş:

```bash
supabase db push   # 0054_cron_auth_header.sql
```

`0054` kurulum eksikse **açık hatayla durur** (sessiz düşmemesi kasıtlı —
bu arızanın ilk hâli tam olarak sessizliğinden dolayı dört ay yaşadı).
JWT biçimini de denetliyor: oraya hex bir string yazılırsa yine patlar.

Yedi tetikleyicinin hepsi bu tek kaydı okur — key rotasyonu yedi ayrı
Vault kaydına dokunmak olmasın diye.

### Doğrulama — asıl kapı bu

```sql
select public.trigger_daily_brief();
select id, status_code, left(content, 200) from net._http_response
order by id desc limit 1;
```

| Gördüğün | Anlamı |
|---|---|
| `200` | ✅ çalışıyor — dört aylık arıza kapandı |
| `401 UNAUTHORIZED_INVALID_JWT_FORMAT` | `cron_gateway_jwt` yok ya da JWT değil |
| `401 Yetkisiz cron cagrisi` | Vault'taki cron secret'ı fonksiyonun env secret'ıyla eşleşmiyor |

Ayrıntı: [`supabase/functions/_shared/CRON_AUTH.md`](supabase/functions/_shared/CRON_AUTH.md)

### ✅ (KAPANDI 2026-09-14) İkiz cron sırrı ayrıldı

`weekly_summary_cron_secret` ve `inflation_fetch_cron_secret` aynı string'di —
biri sızarsa ikisi birden düşerdi. Her birine ayrı `openssl rand -hex 32`
üretildi, `supabase secrets set` + Vault `update_secret` ile yazıldı.

**Doğrulandı:** `trigger_weekly_summary()` → `200 {"sent":0,...,"failures":[]}`
ve `trigger_fetch_inflation()` → `200 {"written":24,"reason":"no_new_data"}`.
Sıfır sayaçlar Pazar gecesi için beklenen; kapının geçildiği `200`'den okunur.

---

## ✅ UYGULANDI: haftalık özet push'u — Faz 2 (2026-09-14)

Fonksiyon dağıtıldı, secret'lar verildi, Vault yazıldı, `0052` uygulandı.
Cron doğrulandı: `weekly-summary = 45 6 * * 1`,
`daily-brief = 45 6 * * 2-5` (Pazartesi susturulmuş ✓).

⚠️ Ama gönderim **yukarıdaki `cron_gateway_jwt` adımına bağlı** — o
yapılmadan tetikleyici gateway'de 401 alır.

**Migration ne yapıyor:** `weekly_summary_log` defteri,
`profiles.weekly_summary_push` kolonu, `trigger_weekly_summary()`,
cron (`45 6 * * 1` = Pazartesi TR 09:45) ve **`daily-brief`'i `1-5` → `2-5`
daraltma**. Sonunda kendi sonucunu doğruluyor: cron kurulmadıysa ya da
brifing susturulamadıysa YÜKSEK SESLE patlıyor (sessizce uygulanmamış bir
cron, "çalıştığı sanılan ama çalışmayan" en pahalı hata sınıfı).

### Kuru koşu (kimseye bildirim gitmez)

```bash
curl -X POST "https://<proje>.supabase.co/functions/v1/weekly-summary" \
  -H "Authorization: Bearer $SERVICE_ROLE_KEY" \
  -H "x-cron-secret: $WEEKLY_SUMMARY_CRON_SECRET" \
  -H "Content-Type: application/json" -d '{"dry_run": true}'
```

Dönen alanlar ve **ne anlama geldikleri**:

| Alan | Anlamı |
|---|---|
| `sent` | gidecek bildirim |
| `skipped_flow` | hafta içinde alım/satım yaptığı için elenen — **en önemlisi** |
| `skipped_coverage` | uçları pencere kenarına 48 saatten uzak olan |
| `skipped_quiet` | eşiğin (%2) altında kalan |
| `skipped_opt_out` | `weekly_summary_push = false` |

### ⚠️ `sent: 0` görmek muhtemelen NORMAL

Kendi hesabınla test ederken büyük olasılıkla `skipped_flow` ya da
`skipped_coverage` altında elenirsin:

- **`skipped_flow`** — hafta içinde alım/satım yaptıysan push GİTMEZ. Bu
  bilinçli bir karar: `snapshots` brüt değer tutuyor, para girişi
  ayıklanmıyor ve "+%30 kazandın" gibi yanlış bir rakam göndermek hiç
  göndermemekten kötü. Ayrıntı: `supabase/functions/weekly-summary/README.md`.
- **`skipped_coverage`** — `snapshots` yalnızca uygulamayı açtığında
  yazılıyor. Hafta başında ve sonunda (48 saat içinde) birer snapshot
  yoksa yüzde eksik bir pencereyi anlatırdı.

Zorla bir gönderim görmek istersen: temiz bir hafta (işlem yapılmamış) +
hafta başı/sonu uygulamayı açmış olmak + `{"min_move_pct": 0}` ile kuru
koşu.

### Doğrulama sorguları

```sql
-- Cron'lar doğru kurulmuş mu? (Pazartesi ikisi birden koşmamalı)
select jobname, schedule from cron.job
 where jobname in ('weekly-summary', 'daily-brief', 'weekly-summary-cleanup')
 order by jobname;
-- beklenen: daily-brief = '45 6 * * 2-5', weekly-summary = '45 6 * * 1'

-- Kime gönderilmiş?
select sent_on, count(*) from weekly_summary_log
 group by sent_on order by sent_on desc limit 5;
```

**Ayrıca:** Ayarlar → BİLDİRİMLER → "Haftalık özet" anahtarı eklendi
(`profiles.weekly_summary_push`, varsayılan açık). Android'de ayrı kanal
(`summary_channel`) — kullanıcı haftalık özeti kapatıp sabah brifingini
açık tutabilir.

Ayrıntı: `supabase/functions/weekly-summary/README.md`

---

## ✅ KAPANDI (2026-09-14 toplu dağıtım): satılan/silinen varlık için push (2026-09-07 → 2026-09-10)

> 11 edge function 2026-09-14'te yeniden dağıtıldı (üstteki 🚨 bölüm, #6); `_shared/positions.ts` düzeltmesi canlıda. Aşağısı tarihçe.


**Belirti:** Tamamen SATILMIŞ hisseler için sinyal bildirimi gelmeye devam
ediyordu ("AVOD ve AGHOL varlıklarımda olmamasına rağmen push'ları geliyor").

**Sebep:** `assets` bir lot tablosu; satış alım satırını silmez, `kind='sell'`
ayrı bir satır yazar. Sunucu yalnızca `kind='buy'` filtreliyor, satışları
netlemiyordu — uygulama net 0 pozisyonu portföyden düşürdüğü için kullanıcı
"bende yok" görüyor, sunucu "hâlâ var" sanıyordu.

**Düzeltme kodda** (`supabase/functions/_shared/positions.ts`) ama **Edge
Function'lar yeniden dağıtılmadan etkili olmaz.** Push'lar sunucudan gidiyor;
uygulama güncellemesi bu hatayı düzeltmez.

```bash
supabase functions deploy analyze-signals
supabase functions deploy daily-brief
```

Doğrulama (push göndermez, yalnızca analiz eder):
```bash
curl -X POST "https://<proje>.supabase.co/functions/v1/analyze-signals" \
  -H "Authorization: Bearer <SERVICE_ROLE_KEY>" \
  -H "x-cron-secret: <ANALYZE_SIGNALS_CRON_SECRET>" \
  -H "Content-Type: application/json" \
  -d '{"dry_run":true}'
```
Yanıttaki `closed_or_deleted_lots` alanı, **satış ya da silme** yüzünden
elenen alım lot'u sayısıdır. Sıfırdan büyükse düzeltme fiilen çalışıyor
demektir; `preview` listesinde satılmış/silinmiş varlıklar artık
görünmemeli.

**Silme tarafı ayrıca ele alındı.** Silmenin asıl mekanizması `deleted_at`
damgasıdır ve sunucu onu zaten eliyordu; ama istemci önce mezar taşını
(`delete_log`) yazıp SONRA damgayı atıyor — arada bağlantı koparsa lot
sunucuda AKTİF kalır, uygulama ise kendi durumunu iyimser güncellediği için
kullanıcı varlığı silinmiş görür. Artık sunucu mezar taşını da dinliyor:
pozisyonun tamamını silen bir `delete_log`'dan ESKİ alım lot'ları
susturuluyor (sonra tekrar alınmışsa bildirim yine gider).

Bu yüzden `assets` sorgusuna `added_date` ve `ref_asset_id` sütunları
eklendi — deploy edilmeden ikisi de okunamaz.

### 🔁 2026-09-10 — aynı dosyada İKİNCİ düzeltme, deploy hâlâ bekliyor

Kullanıcı bildirimi sürüyordu: "sildiğim varlıkların push'ları gelmeye devam
ediyor." Yukarıdaki mezar taşı savunması **tek lot'lu pozisyonlarda hiç
çalışmıyordu** — yani en yaygın durumda.

Sebep: `ref_asset_id` DOLU mezar taşları tamamen atlanıyordu. Eski gerekçe
("o satır zaten fiziksel silinmiştir") yalnızca `deleteAsset` için doğru.
Normal silme yolu `deletePositionLots` ve o YUMUŞAK siliyor: pozisyon tek
lot'luysa mezar taşına `ref_asset_id` yazıp lot'u `deleted_at` ile
damgalıyor. Damga sunucuya ulaşmazsa lot AKTİF kalıyor, mezar taşı da
atlandığı için bildirim gitmeye devam ediyordu.

Artık o mezar taşı, işaret ettiği lot'u — ve **yalnızca** onu — eliyor;
miktarı netten de düşülüyor. Kardeş lot'lar susmuyor (iki lot'lu bir
varlıkta birini silmek diğerini sessizleştirmemeli).

`_shared/positions.ts` yine değişti, yani **aşağıdaki iki komut hâlâ
koşulmalı.** Uygulama tarafındaki eş düzeltme (`analyzePortfolio` artık ham
ledger yerine yalnızca açık pozisyonları geziyor) TestFlight 1.1.4
(1785274310) içinde — ama cron'dan giden push'lar sunucudan üretiliyor ve
onu ancak deploy düzeltir.

Deploy sonrası dry-run'da `closed_or_deleted_lots` sayısı, önceki turdakine
göre ARTMALI: artık tek lot'lu silmeler de eleniyor.

---

## ✅ KAPANDI (2026-09-14): kilit ekranı teması (2026-09-11)

> `push-live-activity` 2026-09-14'te dağıtıldı ve `trigger_live_activity_push()` canlıda `200 {"sent":5}` döndü (#3). Aşağısı tarihçe.


**Belirti:** "Canlı etkinlikler tema rengi sürekli değişiyor; uygulamayı
kill etsem de son seçilen tema kalmalı."

### 1) Birinci sebep: `push-live-activity` HİÇ DAĞITILMAMIŞ olabilir

Temayı push gövdesine koyan sunucu kodu **2026-09-03**'te eklendi
(commit `b5ce9e4`). 2026-09-07 tarihli `docs/archive/SUPABASE_DEPLOY_ADIMLARI.txt`
yalnızca `analyze-signals` ve `daily-brief`'i listeliyor —
`push-live-activity` hiçbir deploy listesinde geçmiyor.

Dağıtılmadıysa sunucudaki ESKİ sürüm `isLightTheme` alanını **hiç
göndermez**; Swift tarafı eksik alanı `false` = KOYU varsayar
(`SandikAttributes.swift`, bilinçli geri uyumluluk). Sonuç tam olarak
kullanıcının gördüğü şey:

| durum | yüzeyi kim besliyor | palet |
|---|---|---|
| uygulama önplanda | ActivityKit yerel `update` | **doğru** |
| uygulama kapalı / 5 dk'lık cron push | eski edge function | **koyu** |

Yani banner uygulamayı her açıp kapadıkça renk değiştirir. **Uygulama
güncellemesi bunu düzeltmez** — hangi build'i kursan sunucu aynı eksik
gövdeyi göndermeye devam eder.

```bash
supabase functions deploy push-live-activity
```

Doğrulama: komut çıktısındaki sürüm/tarih güncel olmalı; sonra kilit
ekranını 5-10 dakika (bir cron turu) izle — palet artık dönmemeli.

### 2) İkinci sebep: tema özetin içine gömülüydü

**Sebep:** tema yalnızca `live_activity_sessions.summary` JSON'unun içinde
taşınıyordu ve o JSON **yalnızca portföy özeti yazılırken** güncelleniyor.
Uygulama kapalıyken kilit ekranını besleyen tek şey bu satır olduğu için,
özetin tazelenmediği her durumda (tema gösterim penceresi dışında
değiştirildi, oturum satırı yeni açıldı, özet eski şema damgası taşıyor)
sunucu ESKİ paletle push atıyordu. Uygulama açılınca doğru palet basılıyor,
kapanınca geri dönüyordu.

**Düzeltme iki parçalı — uygulama güncellemesi TEK BAŞINA yetmez:**

a) Migration (tek satır, geri alınabilir):
```sql
alter table live_activity_sessions
  add column if not exists is_light_theme boolean not null default false;
```
ya da `supabase db push` (dosya: `0050_live_activity_theme.sql`).

b) Edge function (push içeriğini artık bu sütundan okuyor) — yukarıdaki
(1) ile aynı komut, bir kez koşmak ikisini de kapsar:
```bash
supabase functions deploy push-live-activity
```

**Sıra önemli: ÖNCE migration, SONRA function.** Fonksiyon satırı `select('*')`
ile okuduğu için sütun yokken patlamaz, ama sütun gelene kadar eski
(özet içindeki) yedek değeri kullanmaya devam eder.

Koşulmazsa ne olur: uygulama çökmez, kilit ekranı donmaz — tema yine
özet üzerinden taşınır, yani düzeltmenin **yalnızca** uygulama içi ayağı
çalışır ve "kill edince değişiyor" bulgusu sürer.

**Doğrulama (uygulamadan, kod gerekmez):** Profil → (admin) Push Teşhisi →
**6. CANLI ETKİNLİK / TEMA** bölümü. Üç satırı karşılaştır:
* `Yerel karar` — uygulamanın çözdüğü tema,
* `sütun (is_light_theme)` — sunucunun push'a koyduğu değer,
* `özet (summary.isLightTheme)` — eski yedek yol.

"SÜTUN YOK" yazıyorsa migration koşulmamıştır. `Tercih: Sistem` yazıyorsa
temanın cihazla birlikte değişmesi **normaldir** — sabitlemek için Ayarlar'dan
açıkça Açık ya da Koyu seçilmeli.

---

## ✅ KAPANDI: `0049_partner_activity_push.sql` (2026-09-07)

> Defter 2026-09-14'te onarıldı, `db push --dry-run` "up to date" (#19/#20). Aşağısı tarihçe.


`profiles` tablosuna `partner_activity_push` sütunu ekler. Çalıştırılmazsa:
Ayarlar'daki "Ortak hareketi bildirimleri" anahtarı yazmaya çalışır ve hata
verir; günlük brifing de ortak kolunu hiç açamaz (sorgu düşer, brifing
sessizce hisse mesajına döner).

Tek satır, geri alınabilir:
```sql
alter table public.profiles
  add column if not exists partner_activity_push boolean not null default true;
```

---

## 🔑 VAULT ADIMI — üç cron sırrı (2026-09-07)

Üç Edge Function dağıtıldı ve `supabase secrets` tarafı yazıldı. **Kalan tek
adım Vault.** Cron tetikleyicileri sırrı Vault'tan okuyor; Vault'ta karşılığı
yoksa fonksiyon **401** döner ve hiçbir bildirim gitmez.

> ⚠️ **2026-09-14 güncellemesi:** Bu sırlar artık `Authorization` header'ında
> DEĞİL, `x-cron-secret` header'ında gönderiliyor. `Authorization`'a
> service_role JWT'si gidiyor ve o **`cron_gateway_jwt`** adlı ayrı bir Vault
> kaydından okunuyor — bu dosyanın başındaki 🔴 bölüme bak. Aşağıdaki Vault
> mekaniği aynen geçerli; yalnızca sırrın hangi header'da taşındığı değişti.
>
> Aşağıda uyarılan "mükerrer kayıt / `order by` eksikliği" sorunu da `0054`
> ile kapandı: okuma artık `order by created_at desc` yapıyor ve mükerrer
> kayıt varsa uyarı basıyor.

Sırların gerçek değerleri repoya YAZILMADI (bu dosya git'te izleniyor).
Değerler şurada:
`%LOCALAPPDATA%\Temp\claude\c--projects-PortfoyTakip\<oturum>\scratchpad\`
→ `pa.txt` (price alerts), `cn.txt` (calendar nudge), `db.txt` (daily brief).

Supabase Dashboard → SQL Editor'da, `<...>` yerlerine o dosyaların içeriğini
koyarak çalıştır:

```sql
-- Mükerrer kayıt YARATMA: 0034'te belgelendiği gibi vault.create_secret
-- her çağrıda YENİ satır ekler ve 0046/0048'deki okuma `order by`
-- içermediği için hangisinin okunacağı garanti değildir.
-- Bu blok varsa günceller, yoksa oluşturur.
do $$
declare
  s record;
begin
  for s in
    select * from (values
      ('price_alerts_cron_secret',   '<pa.txt icerigi>'),
      ('calendar_nudge_cron_secret', '<cn.txt icerigi>'),
      ('daily_brief_cron_secret',    '<db.txt icerigi>')
    ) as t(nm, val)
  loop
    if exists (select 1 from vault.secrets where name = s.nm) then
      perform vault.update_secret(
        (select id from vault.secrets where name = s.nm order by created_at desc limit 1),
        s.val, s.nm, null);
    else
      perform vault.create_secret(s.val, s.nm, null);
    end if;
  end loop;
end $$;

-- Doğrulama: her ad için TEK satır olmalı.
select name, count(*) from vault.decrypted_secrets
 where name in ('price_alerts_cron_secret','calendar_nudge_cron_secret',
                'daily_brief_cron_secret')
 group by name;
```

Sonra kuru koşu yap (kimseye bildirim gitmez) — `<secret>` yerine ilgili
dosyanın içeriği:

```bash
curl -X POST "https://ybdbzouzhzwthjgwlbmk.supabase.co/functions/v1/check-price-alerts" \
  -H "Authorization: Bearer <pa.txt>" \
  -H "Content-Type: application/json" -d '{"dry_run": true}'
```

`200` + kaç kişiye gideceği dönerse kurulum tamamdır; `401` dönerse Vault
değeri `supabase secrets` değeriyle eşleşmiyordur.

---

## 📊 GENEL DURUM

✅ **Bende biten kod işleri:**
- Marka: `com.sandik.app`, label "sandık"
- Güvenlik: yasaklı izin silindi, db_logs PII maskeleme, secrets → dart-define, ProGuard/R8 aktif
- Hesap silme akışı: UI + AuthService + Edge Function + SQL migration
- 6 adet P0 crash fix
- Supabase timeout (15sn)
- friendlyError helper + 8 yerde uygulama
- Register'a KVKK + Açık Rıza checkbox'ları
- 9 adet hukuki belge (TR + EN)

---

## ✅ (KAPANDI) DM Sans fontları — Xcode adımı GEREKMİYOR

Fontlar `ios/SandikWidget/Fonts/` altına konuldu, `Info.plist`'e
`UIAppFonts` kaydı yapıldı ve **`project.pbxproj` doğrudan düzenlenerek**
SandikWidget hedefinin *Copy Bundle Resources* fazına eklendi.

Yani Xcode açmana gerek yok — GitHub Actions'taki build fontları
kendiliğinden paketleyecek.

**TestFlight'ta doğrulama:** kilit ekranındaki "Sandık" yazısı ve rakamlar
uygulamanın içindeki başlıklarla aynı karakter biçiminde olmalı. Sistem
fontuna (SF Pro) düşmüş görünüyorsa `UIAppFonts` kaydı ya da hedef üyeliği
bozulmuş demektir.

---

## 📅 KISMEN TAMAM: TÜİK Enflasyon Kancası (2026-09-07)

1. ✅ `supabase functions deploy calendar-nudge` — dağıtıldı
2. ✅ `supabase secrets set CALENDAR_NUDGE_CRON_SECRET` — yazıldı
3. ⬜ **KALDI —** Vault → `calendar_nudge_cron_secret` (bkz. aşağıdaki
   "VAULT ADIMI" bölümü; bu yapılmadan cron 401 alır)
4. ✅ Migration `0048_calendar_nudge.sql` — koşuldu

**TÜFE endeksi dolu değilse bildirim gitmez** — endeks artık otomatik
çekiliyor ama EVDS anahtarı gerekiyor (bkz. "TEK ADIM KALDI: TÜFE
otomatik çekimi").

⚠️ **2026-09-14 sonrası:** `0053` bu kancanın ayın 4'ündeki ikinci turunu
açıyor ve fonksiyon gönderim defterini okuyacak şekilde güncellendi.
`supabase functions deploy calendar-nudge` YAPILMADAN migration koşulursa
çift bildirim gider.

Ayrıntı: `supabase/functions/calendar-nudge/README.md`

---

## 🔔 KISMEN TAMAM: Fiyat Alarmları (2026-09-07)

Kod hazır; kullanıcı Ayarlar → "Fiyat alarmları"ndan kurabiliyor ama
**Vault adımı yapılmadan hâlâ hiçbir alarm çalmaz.**

1. ✅ `supabase functions deploy check-price-alerts` — dağıtıldı
2. ✅ `supabase secrets set PRICE_ALERTS_CRON_SECRET` — yazıldı
3. ⬜ **KALDI —** Vault → `price_alerts_cron_secret` (bkz. "VAULT ADIMI")
4. ✅ Migration `0046_price_alerts.sql` — koşuldu

Kuru koşu (kimseye bildirim gitmez):

```bash
curl -X POST "https://<proje>.supabase.co/functions/v1/check-price-alerts" \
  -H "Authorization: Bearer $SERVICE_ROLE_KEY" \
  -H "x-cron-secret: $PRICE_ALERTS_CRON_SECRET" \
  -H "Content-Type: application/json" -d '{"dry_run": true}'
```

Ayrıntı: `supabase/functions/check-price-alerts/README.md`

---

## 🔑 TEK ADIM KALDI: TÜFE otomatik çekimi — EVDS anahtarı (2026-09-14)

Reel getiri rozeti ("enflasyonun 6,4 puan önündesin") ve Özet sekmesinin
TÜFE satırları `inflation_index` tablosuna bağlı. **Tablo artık ELLE
doldurulmuyor** — `fetch-inflation` edge function'ı her ayın 3'ünde
TCMB EVDS'den çekiyor.

**Aylık bakım BİTTİ.** Yapman gereken tek şey bir kerelik anahtar:

### 1) EVDS anahtarı al (5 dakika, ücretsiz)

evds2.tcmb.gov.tr → üye ol → **Profil → API Anahtarı**

### 2) Dağıt

```bash
# ✅ YAPILDI — fonksiyonlar dağıtıldı, cron secret'ı + Vault yazıldı,
#              0053 uygulandı, calendar-nudge yeniden dağıtıldı.
#              Cron doğrulandı: fetch-inflation 10:05 < nudge 10:15 ✓

# ⬜ KALAN TEK ŞEY — EVDS anahtarı:
supabase secrets set EVDS_API_KEY="<evds-anahtarin>"
```

⚠️ Ayrıca **yukarıdaki `cron_gateway_jwt`** adımı yapılmadan bu tetikleyici
de gateway'de 401 alır (`inflation_index` şu an boş — çekim hiç
çalışmamış olabilir).

### ⚠️ `calendar-nudge` neden yeniden dağıtılmalı

Migration, takvim kancasının **ayın 4'ündeki ikinci turunu açıyor** (veri
bir gün geç yayımlanırsa o ayın kancası kaçmasın diye). Bu tur ancak
fonksiyon **gönderim defterini** okuyorsa güvenli.

Eski sürümde kalırsa: veri 3'ünde zamanında girildiğinde **iki bildirim**
gider — yani `0048`'in ikinci turu kapatma sebebinin aynısı geri gelir.

### Anahtarı almadan ne olur

Hiçbir şey bozulmaz. Fonksiyon `no_api_key` döner ve **tabloya yazmaz**;
tablo boş kaldığı için rozet de görünmez (bugünkü durumun aynısı). Yarım
bir entegrasyonla tabloyu bozmaktansa kapalı kalması tercih edildi.

### Doğrulama

```bash
# Tabloya YAZMADAN — ne çekeceğini söyler
curl -X POST "https://<proje>.supabase.co/functions/v1/fetch-inflation" \
  -H "Authorization: Bearer $SERVICE_ROLE_KEY" \
  -H "x-cron-secret: $INFLATION_FETCH_CRON_SECRET" \
  -H "Content-Type: application/json" -d '{"dry_run": true}'
```

İlk gerçek koşu **24 ay** geriye gider. Rozet 365 günlük pencere
kullanıyor, yani en az **13 ay** gerekiyor (başlangıç ayı + son açıklanan
ay); 24 ay pencereyi rahatça dolduruyor.

```sql
select count(*) as ay_sayisi, min(period), max(period) from inflation_index;
```

**Sonra:** Remote Config → `real_return_enabled` → `true`. Tablo dolu olsa
bile bu bayrak kapalıysa rozet görünmez.

### 🚨 Bir gün gelecek: baz yılı değişimi

TÜİK baz yılını değiştirdiğinde (ör. 2003=100 → 2025=100) endeks
SIFIRLANIR ve eski satırlarla yeni satırlar karşılaştırılamaz. Fonksiyon
bunu yakalayıp **yazmayı reddediyor** (`base_year_break`, HTTP 409) —
çünkü bölme "−%95 enflasyon" gibi anlamsız bir sonuç verirdi.

O gün geldiğinde bu senin kararın olacak: yeni seriyi ayrı mı tutmak,
eski satırları mı silmek, ikisini bir dönüşüm katsayısıyla mı birleştirmek.
Otomatik çözülmez ve sessizce yanlış yapmasın diye kasten durduruluyor.

Ayrıntı: `supabase/functions/fetch-inflation/README.md`
Migration: `0045_inflation_index.sql` (tablo), `0053_fetch_inflation.sql` (çekim)

---

## 📨 KISMEN TAMAM: Sabah Brifingi (2026-09-07)

**Vault adımı yapılmadan hiçbir kullanıcıya bildirim gitmez.**

1. ✅ `supabase functions deploy daily-brief` — dağıtıldı
2. ✅ `supabase secrets set DAILY_BRIEF_CRON_SECRET` — yazıldı
   (FCM_PROJECT_ID ve FCM_SERVICE_ACCOUNT_JSON zaten vardı)
3. ⬜ **KALDI —** Vault → `daily_brief_cron_secret` (bkz. "VAULT ADIMI")
4. ✅ Migration `0044_daily_brief.sql` — koşuldu

**Önce kuru koşu yap** — kimseye bildirim gitmeden kaç kişiye gideceğini
söyler:

```bash
curl -X POST "https://<proje>.supabase.co/functions/v1/daily-brief" \
  -H "Authorization: Bearer $SERVICE_ROLE_KEY" \
  -H "x-cron-secret: $DAILY_BRIEF_CRON_SECRET" \
  -H "Content-Type: application/json" -d '{"dry_run": true}'
```

Ayrıntı: `supabase/functions/daily-brief/README.md`

---

## ✅ KAPANDI: `0027_soft_delete_lots.sql` (2026-08-11)

> Canlıda uygulanmış (yumuşak silme aylardır çalışıyor; defter 2026-09-14'te doğrulandı). Aşağısı tarihçe.


**Ne:** `assets` tablosuna `deleted_at TIMESTAMPTZ` sütunu + aktif kayıtlar
için kısmi indeks.

**Neden gerekli:** Silme artık FİZİKSEL değil, YUMUŞAK. Lot'lar yerinde
kalır ve damgalanır; böylece silinen varlığın Alım/Satım/Temettü satırları
"Portföy Hareketleri"nde durmaya devam eder. Toplamlar/grafik/aggregate
damgalı kayıtları eler (`Asset.isActive`).

**Uygulanmazsa ne olur:** Silme UPDATE'i patlar (bilinmeyen sütun) →
kullanıcı varlık silemez. Bloker.

**Nasıl:**
```bash
supabase db push
```
veya Dashboard → SQL Editor → `supabase/migrations/0027_soft_delete_lots.sql`.

**Geriye dönük uyumlu:** Mevcut satırlarda NULL = aktif, davranış değişmez.
Daha önce FİZİKSEL silinmiş kayıtlar geri gelmez (veri yok) — bu migration
öncesi silinen varlıkların geçmişi kurtarılamaz.

---

## ✅ UYGULANDI: `0026_delete_log_count.sql` (2026-08-11)

`assets.deleted_count INTEGER NOT NULL DEFAULT 0` sütunu eklendi. Silme
artık lot başına değil, pozisyon başına TEK kayıt yazıyor ve kaç ledger
satırının silindiğini bu sütunda taşıyor → "Silindi · 3 kayıt".

Eski `delete_log` satırlarında sütun 0 kalır; uygulama 0'ı "sayı bilinmiyor"
sayıp düz "Silindi" gösterir. Bekleyen bir iş yok.

---

## 💰 MONETİZASYON: `paywall_enabled` bayrağı (2026-07-13)

**Şu an durum:** Paywall UI iskeleti hazır ama **Firebase Remote Config** üzerinden `paywall_enabled = false` ile kapalı. Kullanıcı hiçbir premium/ödeme ekranı görmüyor.

**Açman gerekli olduğunda sıra:**

1. **App Store Connect + Google Play Console** — 2 subscription ürünü oluştur (aynı product ID'ler):
   - `sandik_premium_monthly`
   - `sandik_premium_yearly`
2. **RevenueCat Dashboard:** proje aç → iOS/Android app'leri bağla → `premium` entitlement + `default` offering tanımla → iOS/Android API key'lerini al
3. Bana bildir → RevenueCat SDK entegrasyonunu yaparım ([paywall_screen.dart:120, :140](lib/screens/paywall_screen.dart) TODO'ları)
4. **Firebase Console → Remote Config → `paywall_enabled` → `true` → Publish**
5. Uygulama açılışında UI otomatik gelir, kod push'una gerek yok

Detay: [MONETIZATION_ROADMAP.md](MONETIZATION_ROADMAP.md#-master-kill-switch-paywall_enabled-2026-07-13)

---

❌ **Senin yapacakların — 7 ana başlık, 4-6 iş günü:**

| Sıra | İş | Tahmini süre | Bloker? |
|---|---|---|---|
| 1 | Marka kararları (logo, domain, e-posta) | 1 gün | Evet — diğer her şey buna bağlı |
| 2 | Tüzel kişilik & hukuki TODO'ları doldur | 1-2 gün | Evet — yayın bloker |
| 3 | Web sayfası (hukuki + hesap silme) | 1 gün | Evet — Play Store bloker |
| 4 | Release keystore oluştur | 30 dk | Evet — Play upload bloker |
| 5 | Supabase deploy (migration + Edge Function) | 30 dk | Evet — hesap silme bloker |
| 6 | Google Play Console hesap ve listing | 1 gün | Evet |
| 7 | Manuel test (özellikle hesap silme) | 4 saat | Evet |

---

## 1. 🎨 MARKA KARARLARI (önce bu)

Bunlar sonraki her şeyin temeli. Önce karar verelim ki ben de URL'leri / e-posta'ları kodda yerine koyabileyim.

### 1.1 Domain Adı

İhtiyacın olan: Web sitesi için bir domain (hukuki belgeleri + hesap silme formunu host edeceksin).

**Öneri:** `sandik.app` veya `sandik.com.tr` veya `sandikapp.com`

- **Nereden alınır:** namecheap.com, godaddy.com, isimtescil.net (TR)
- **Tahmini maliyet:** Yıllık ~$15-100 (uzantıya göre)
- **Süreç:** Whois bilgisi gizli olsun (privacy protection — çoğu kayıtçıda ücretsiz)

✅ Karar: alan adı yok; web adresleri `https://yasincirali.github.io/sandikapp/...` (GitHub Pages, `docs/`). Mağazaya `sandik.app` adresi GİRİLMEZ, açılmaz (yasin 7 Kas 00:43: mağaza linkleri açılmıyor).

### 1.2 İletişim E-posta

İhtiyacın olan: Destek + KVKK başvuruları + Apple/Google reviewer için.

**Öneri:** `destek@sandik.app` veya `info@sandik.app`

- **Nereden alınır:** Google Workspace ($6/ay/kullanıcı), Zoho Mail (ücretsiz tier var), domain sağlayıcının mail servisi
- **Asgari:** Spam dolu kişisel Gmail değil, domain'inin mail'i.
- **Önerilen:** Ayrıca `kvkk@sandik.app` ve `privacy@sandik.app` alias'ları aç (KVKK başvuruları + GDPR requests için ayrı kanal).

Şu an kodda `destek@sandik.app` placeholder var.

### 1.3 App Store / Play Store Görünen İsim

**Karar verildi: "Sandık" (büyük S, dotless ı).** Arama bulunabilirliği için
tüm yüzeylerde tek yazım kullanılıyor:

- Android `strings.xml` → `Sandık` ✅ (kodda güncellendi)
- iOS `CFBundleDisplayName` → `Sandık` ✅ (eski değer `SANDIK` idi, düzeltildi)
- `store_listing/tr-TR/title.txt` → `Sandık: Portföy Takibi` ✅ (22/30 karakter)
- `store_listing/en-US/title.txt` → `Sandık: Portfolio Tracker` ✅ (25/30 karakter)

**Ayraç kararı (2026-08-09):** Başlıkta em dash (`—`) yerine iki nokta (`:`)
kullanılıyor. Bir sonraki release'de App Store Connect'e girilecek isim
budur; repo ile Console'un birebir aynı kalması için buradaki dosyalar da
güncellendi.

**⚠️ SENİN YAPMAN GEREKEN — Play Console'daki başlık repodan okunmaz.**
Store listing metinleri Console'a elle girilir; repodaki `store_listing/`
dosyaları yalnızca kaynak metindir. "Sandık" araması sonuç vermiyorsa asıl
sebep büyük ihtimalle Console'daki başlığın hâlâ eski yazımda olmasıdır.

Play Console → Grow → Store presence → Main store listing:
1. **App name** alanına `Sandık: Portföy Takibi` yaz
   (`store_listing/tr-TR/title.txt` içeriğiyle birebir aynı)
2. **Short description** → `store_listing/tr-TR/short_description.txt`
3. **Full description** → `store_listing/tr-TR/full_description.txt`
4. Kaydet → yayına alınması genelde birkaç saat, arama indeksine tam
   yansıması **birkaç güne kadar** sürebilir. Hemen sonuç bekleme.

**Not:** Play Store'un arama indeksi Türkçe diakritiklerde tam eşleşmeye
yakın davranıyor; bu yüzden `full_description.txt` içine "Sandık / sandık /
SANDIK / Sandik / sandik" varyantlarını içeren bir ARAMA bölümü eklendi.
Anahtar kelime doldurma (keyword stuffing) sayılmaması için varyantlar tek
bir doğal cümlede tutuldu — bu bölümü şişirme, politika ihlali riski var.

### 1.4 Logo & Görsel Asset'ler

Şu anda mevcut: `assets/images/sandik_icon.png` (launcher), `sandik_logo.svg`.
Yükleme işareti 2026-09-24'ten beri vektör (`lib/theme/yukleme_isareti.dart`);
`loading.gif` kaldırıldı.

**Eksik / iyileştirilmeli:**
- **Adaptive icon foreground** (Android 8+): `assets/images/sandik_icon_fg.png` — saydam arkaplanlı, kenarlardan %33 boşluk bırakılmış (Android masking için). 1024x1024 PNG.
- **Adaptive icon background**: tek renk (`#0A1E15` — Sandik.background) yeterli.
- **Monochrome icon** (Android 13+ themed icons): siyah-beyaz silüet, 1024x1024.
- **Feature graphic** (Play Store): 1024x500 PNG/JPG. Logo + tagline.
- **Screenshot setleri** (en az 2, max 8):
  - Telefon: 1080x1920 minimum (örn. portföy listesi, varlık ekleme, performans grafiği, ortaklık, settings).
  - 7" tablet: opsiyonel ama önerilir.

**Maliyet seçenekleri:**
- Kendin yap: Figma ücretsiz, Canva $0-12/ay.
- Freelancer: fiverr.com ~$50-200, upwork.com daha pahalı ama kaliteli.
- Bir tasarımcı arkadaş varsa o ☺

---

## 2. 📜 HUKUKİ TODO'LAR (yayın bloker)

`legal/` klasöründeki 9 belgenin içinde `[ŞİRKET ADI]`, `[ADRES]` gibi placeholder'lar var. Hepsini gerçek değerle değiştirmen gerek.

### 2.1 Tüzel Kişilik Kararı (KRİTİK)

**Üç senaryo var, hangisi sende?**

#### Senaryo A — Bireysel girişimci (şirket yok)
- Veri sorumlusu: **Sen, ad-soyad** ile.
- Adres olarak ev adresi vermek istemiyorsan: sanal ofis hizmeti (~₺500/ay) veya muhasebecinin adresi.
- **VERBİS:** Bireysel veri işleyici muafiyet eşikleri var (yıllık ciro <100M TL VE çalışan <50 olanlar muaf olabilir). kvkk.gov.tr/Icerik/2030 → Verbis Hakkında. Muaf olsan bile KVKK Madde 10 aydınlatma yükümlülüğü devam eder.
- **Vergi:** Yıllık geliri ₺580.000 üstüne çıkarsa (2025 sınırı, yıllık güncelleniyor) basit usul vergi mükellefi ol.
- **Risk:** Şirketleşmeden uygulamadan gelir elde edersen vergi denetimi açar.

#### Senaryo B — Limited Şirket / Anonim Şirket
- Kuruluş maliyeti: ~₺15-30k (noter, sicil, muhasebeci, ilk ay).
- Aylık sabit gider: muhasebeci ₺2.5-5k.
- **Avantaj:** Vergi planlaması, sorumluluk şirkette, profesyonel görünüm.
- **VERBİS:** Çoğunlukla zorunlu.

#### Senaryo C — Şahıs şirketi (basit)
- Kuruluş ~₺3-5k. Vergiler şahıs üzerinden.
- Limited'in light versiyonu. App'ten ciddi gelir beklemiyorsan başlangıç için OK.

**Benim önerim:** App'i önce yayınla, kullanıcı bul, sonra para kazanmaya başlarken Senaryo C'ye geç. **Yayın için bireysel girişimci olarak başlayabilirsin** — sadece tüm hukuki belgelerde "Şirket" yerine "Veri Sorumlusu" sıfatıyla kendi adın ve sanal ofis adresinle imzala.

⚠️ **Karar al:** A, B veya C? Avukat veya muhasebeciyle 1 saatlik konsültasyon (~₺500-1000) çok mantıklı.

### 2.2 Placeholder'ları Doldur

Aşağıdaki tabloyu doldur, sonra tüm `legal/*.md` dosyalarında bulup değiştir.

| Placeholder | Senin değer |
|---|---|
| `[ŞİRKET ADI]` | (örn. "Yasin Çıralı" veya "Sandık Yazılım Ltd. Şti.") |
| `[AÇIK ADRES]` | (sanal ofis veya gerçek adres) |
| `[VERGİ NO]` | (varsa) |
| `[VERBİS NO]` | (varsa; muafsanız "Muaf — Madde 16") |
| `[KEP ADRESİ]` | (Limited/AŞ ise zorunlu; bireysel iseniz opsiyonel) |
| `[İLETİŞİM E-POSTA]` | (örn. destek@sandik.app) |
| `[TELEFON]` | (opsiyonel; girersen iş telefonu) |
| `[WEB SİTESİ]` | (örn. https://sandik.app) |
| `[YETKİLİ MAHKEME]` | (yerleşim yerin; örn. "İstanbul Anadolu") |
| `[DPO İSİM/E-POSTA]` | (Data Protection Officer — şirketsen ve verişlemen büyükse zorunlu, bireysel için yok) |
| `[EU REPRESENTATIVE]` | (AB pazarına ciddi servis veriyorsan zorunlu — başlangıçta atla) |

**Pratik komut** (placeholder'ı bul):
```bash
grep -rn "\[" legal/ | grep -v "^Binary" | grep -E "\[[A-Z]"
```

### 2.3 Hukuki Onay

> **2026-10-04 kullanıcı kuralı — bu bölümün yerine geçer:** avukata
> sorulmuyor. Yeni sürüm gelince sürüm artırılır ve müşteriye onaylatılır
> (yeniden onay kapısı); sözleşme ve rıza metinleri uygulamanın gerçek
> davranışına uydurulur. Aşağıdaki 2026-05 notu arşivdir.

~~Hazırladığım belgeler **kapsamlı şablon**. Ama **bir avukatla** mutlaka iki şeyi onaylat:~~

1. **Yatırım disclaimer'ı** — SPK avukatına: "Çoklu kullanıcı ortaklık özelliği 'kollektif portföy yönetimi' olarak yorumlanabilir mi?" sorusunu sor. Risk varsa "ortaklık" özelliğini "salt görüntüleme" olarak kısıtla.
2. **KVKK uygulanabilirliği** — KVKK avukatına: tüzel kişilik kararına göre VERBİS zorunlu mu, açık rıza metni yeterli mi.

**Avukat ücreti:** ~₺2-5k tek seferlik review (network'üne sor, KVKK + bilişim hukuku odaklı biri).

---

## 3. 🌐 WEB SAYFASI (Play Store BLOKER)

Google Play, hesap silme için **halka açık bir web URL** istiyor. Ek olarak privacy policy URL'i de zorunlu. Tek bir basit site yetiyor.

### 3.1 En Hızlı Yol: GitHub Pages (ÜCRETSİZ)

1. GitHub'da `sandik-website` adında yeni repo aç (public).
2. Şu dosyaları root'a koy:
   - `index.html` — landing page (logo, "App Store'dan indir" linki, hukuki link'leri)
   - `privacy.html` — `legal/tr/PRIVACY_POLICY.md` Markdown → HTML çeviri
   - `privacy-en.html` — `legal/en/PRIVACY_POLICY.md`
   - `terms.html` — Türkçe Terms
   - `terms-en.html`
   - `kvkk.html` — KVKK Aydınlatma Metni
   - `acik-riza.html` — Açık Rıza Metni
   - `data-deletion.html` — `legal/DATA_DELETION_REQUEST_FORM.md` içindeki HTML form
3. Settings → Pages → Source: `main` branch, `/` (root) → Save.
4. Domain bağla: Settings → Pages → Custom domain → `sandik.app` (DNS A record gerekir).

**Markdown → HTML için:** pandoc, marked-cli, veya en kolayı: https://stackedit.io üzerinde her dosyayı yapıştır + sağ taraftan "Export as HTML" indir.

### 3.2 Daha Profesyonel: Vercel / Netlify (ÜCRETSİZ)

- Next.js veya Astro ile statik site. Hızlı, SEO uyumlu.
- 2-3 saatlik iş.

### 3.3 Minimum Gereksinim

Aşağıdaki URL'ler **çalışır durumda** olmalı (Play Store reviewer click eder):

- `https://yasincirali.github.io/sandikapp/privacy/` (TR + EN dil seçici)
- `https://yasincirali.github.io/sandikapp/terms/`
- `https://yasincirali.github.io/sandikapp/legal/kvkk/`
- `https://yasincirali.github.io/sandikapp/data-deletion/` (form ile)
- `https://yasincirali.github.io/sandikapp/legal/acik-riza/`

Tüm bu URL'ler kodda referans veriliyor (`lib/screens/settings_screen.dart` ve `register_screen.dart`).

### 3.4 Data Deletion Form Backend

`data-deletion.html` formunda kullanıcı talep gönderecek. İki seçenek:

**Basit:** Formspree (ücretsiz tier 50 istek/ay) — formu Formspree endpoint'ine post et, email olarak sana gelir.

**Gelişmiş:** Supabase Edge Function ile bir "deletion-request" tablosuna yaz, sana her istek için email bildirimi (kullanıcı uygulama içinden silmek yerine bu yolu seçerse).

---

## 3.5 🛡️ MobSF — Yayın öncesi APK güvenlik taraması (önerilir)

Mağazaya göndermeden önce derlenmiş APK/IPA'yı MobSF ile bir kez tara:
binary'ye sır sızmış mı, manifest/imza sertleştirmesi doğru mu.

- **CI'da otomatik:** `v*` tag push'unda `.github/workflows/mobsf-scan.yml`
  çalışır ve `mobsf-report.json` artefaktını üretir. İstersen Actions
  sekmesinden elle de tetikleyebilirsin (`workflow_dispatch`).
- **İsteğe bağlı secret:** `MOBSF_API_KEY` (yoksa CI-yerel sabit kullanılır).
- **Yerelde çalıştırma ve raporu okuma:** [`docs/security/mobsf.md`](docs/security/mobsf.md).

⚠️ MobSF **Dart iş mantığını okuyamaz** — yalnızca kabuğu (manifest, native
lib, gömülü string) denetler. Kaynak-seviyesi güvenlik incelemesi ayrıdır
(bkz. `SECURITY_AUDIT_2026_08.md`). İkisi birbirini tamamlar.

---

## 4. 🔐 RELEASE KEYSTORE OLUŞTUR (Play upload BLOKER)

Bu **çok kritik** — keystore'u kaybedersen Play Store'a güncelleme yükleyemez, uygulamayı baştan yeni paket adıyla yayınlamak zorunda kalırsın. **Yedekle.**

### 4.1 Keystore Üret

Bilgisayarında JDK kuruluysa (Android Studio kurduğun için var):

```bash
cd c:/projects/PortfoyTakip/android
keytool -genkey -v -keystore upload-keystore.jks -keyalg RSA -keysize 2048 -validity 10000 -alias upload
```

Sorulacaklar:
- **Keystore password:** Güçlü bir şifre seç (16+ karakter). NEVER UNUTMA.
- **Key password:** Aynı şifre olabilir (basitlik için).
- **First/last name:** Ad Soyadın.
- **Organizational unit:** boş geç.
- **Organization:** "sandık" veya şirket adın.
- **City:** İstanbul (veya bulunduğun yer).
- **State:** Türkiye.
- **Country code:** TR.
- "Is this correct?" → yes.

Sonuç: `android/upload-keystore.jks` dosyası oluşur.

### 4.2 key.properties Dosyası

`android/key.properties` (gitignore'da, commit edilmez):

```properties
storePassword=YUKARIDAKI_KEYSTORE_SIFRESI
keyPassword=YUKARIDAKI_KEY_SIFRESI
keyAlias=upload
storeFile=../upload-keystore.jks
```

Şablon var: `android/key.properties.example` — kopyala ve değerleri gir.

### 4.3 YEDEK AL — 3 ayrı yere

Bunlar kaybolursa uygulama "ölür". 3 ayrı yere yedek tut:

1. **Şifreli USB / harici disk** (offline yedek)
2. **Bulut storage** (Google Drive / iCloud / 1Password) — şifreli klasör içinde
3. **Fiziksel kâğıda yaz** (keystore + key alias + şifreler) ve cüzdana/kasaya koy

Yedek dosyalar:
- `upload-keystore.jks`
- `key.properties`
- Bu şifrelerin yazılı olduğu güvenli not

### 4.4 Test Et

```bash
cd c:/projects/PortfoyTakip
flutter build appbundle --release
```

Başarılıysa: `build/app/outputs/bundle/release/app-release.aab` dosyası üretildi → Play Store'a yüklenebilir.

Hata alırsan key.properties yolu yanlış olabilir; `storeFile=../upload-keystore.jks` `app/build.gradle.kts`'in olduğu dizinden bir üst dizine bakıyor demek (yani `android/upload-keystore.jks`).

---

## 5. ☁️ SUPABASE DEPLOY (hesap silme BLOKER)

Hesap silme akışı için backend tarafında 3 şey yapman gerek.

### 5.1 Supabase CLI Kur

```bash
# Windows (Scoop)
scoop install supabase

# veya manuel: https://supabase.com/docs/guides/cli/getting-started
```

### 5.2 Projeye Bağlan

```bash
cd c:/projects/PortfoyTakip
supabase login        # tarayıcı açar, login
supabase link --project-ref <SENIN_PROJECT_REF>
```

`<SENIN_PROJECT_REF>` = Supabase dashboard URL'inden `https://supabase.com/dashboard/project/XXXX` → XXXX kısmı.

### 5.3 Migration'ı Uygula

```bash
supabase db push
```

Bu komut `supabase/migrations/0007_account_deletion_log.sql` dosyasını gerçek DB'ye uygular. Tablo oluşur.

**Eğer "no schema migration" hatası alırsan:** Önce `supabase db pull` ile mevcut şemayı sync et, sonra push et. Veya Supabase Dashboard → SQL Editor'e gir, dosyanın içeriğini yapıştır, Run.

### 5.4 Edge Function Secret Set Et

```bash
# Hash salt — production'da random 64-character olmalı
supabase secrets set DELETION_HASH_SALT="$(openssl rand -hex 32)"
```

openssl yoksa: PowerShell'de `[guid]::NewGuid().ToString() + [guid]::NewGuid().ToString()` ile 64-char random üret.

### 5.5 Edge Function Deploy

```bash
supabase functions deploy delete-account
```

Output: `Function delete-account deployed successfully`.

### 5.6 Test Et

1. Test hesabı oluştur (uygulamadan).
2. Settings → Hesabımı Sil → şifre gir → onayla.
3. Supabase Dashboard → Authentication → Users: kullanıcı silinmiş olmalı.
4. Supabase Dashboard → Table Editor → `account_deletion_log`: 1 satır eklenmiş olmalı (anonim hash + email_domain).
5. Aynı e-posta ile tekrar register dene: "yeni hesap" gibi davranmalı, eski veri gelmemeli.

⚠️ **Eğer hata alırsan:** Edge Function loglarına bak: Supabase Dashboard → Edge Functions → delete-account → Logs.

---

## 6. 📱 GOOGLE PLAY CONSOLE

### 6.1 Hesap Aç

- **URL:** https://play.google.com/console
- **Maliyet:** $25 tek seferlik (lifetime).
- **Gerekli:** Google hesabı, kredi kartı, kimlik (TC kimlik için pasaport scan'i isteyebilir).
- **Süreç:** Genelde 1-2 gün içinde onaylanır.

### 6.2 Uygulama Oluştur

Play Console → Create app:
- **App name:** `Sandık: Portföy Takibi` (`store_listing/tr-TR/title.txt` ile birebir)
- **Default language:** Türkçe
- **App or game:** App
- **Free or paid:** Free
- **Declarations:** Uyguluyor mu uymuyor mu? Hepsi onayla.

### 6.3 Listing Doldur

Şu sekmeleri tamamla:
- **Main store listing:**
  - Short description (80 char): "Hisse, fon, döviz ve altın portföyünüzü kolayca takip edin."
  - Full description (4000 char): Özellikler, hedef kitle, gizlilik vurgusu (KVKK uyumlu). Sana taslak yazayım dersen söyle.
  - Icon: 512x512 PNG (mevcut launcher'ın yüksek çözünürlüklü versiyonu)
  - Feature graphic: 1024x500
  - Screenshots: minimum 2, maksimum 8 (telefon 16:9 oranlı)
- **Store settings:**
  - App category: Finance
  - Tags: portfolio, finance, tracker
  - Contact details: support email + privacy policy URL + website
- **Privacy policy:** `https://yasincirali.github.io/sandikapp/privacy/` (sayfa hazır olmalı)
- **App content:**
  - Privacy policy URL ✓
  - Ads: No
  - Content rating: IARC questionnaire (~15 soru, ~10 dk). Finance, no violence, no gambling → muhtemelen Everyone / Mature 17+
  - Target audience: 18+ (yatırım uygulaması)
  - News app: No
  - Data safety: KVKK formundan veri envanteri kopyala
  - Government apps: No
  - Financial features: ✓ Manage personal finance / Track investments
- **Account deletion:**
  - In-app deletion: ✓ Available
  - Web URL: `https://yasincirali.github.io/sandikapp/data-deletion/`

### 6.4 Internal Testing Track

İlk yayında **production'a değil internal test'e** yükle.

1. **Testing → Internal testing → Create new release**
2. Upload `app-release.aab`
3. Release notes (TR + EN): "İlk sürüm"
4. **Testers:** Email listesi oluştur (kendin, eşin, arkadaşların — max 100 kişi).
5. **Save → Review release → Start rollout to internal testing**
6. 2-4 saat sonra tester'lar Play Store'da app'i görebilir (özel link ile).

### 6.5 Production'a Geç

Internal testing 1-2 hafta sorunsuz çalıştıktan sonra:
- Crash rate < %1
- Negatif feedback yok
- ANR (App Not Responding) rate < %0.5

→ **Closed testing → Open testing → Production** kademeli geçiş.

İlk Production yükleme **2-7 gün** review alır (Türk app'lerinde genellikle 1-3 gün).

---

## 7. 🧪 MANUEL TEST PLANI

Yayından önce mutlaka şu akışları **gerçek emülatörde** test et:

### 7.1 Kritik Akışlar
- [ ] Yeni hesap aç (Register) — 3 onay kutusu zorunlu çalışıyor mu?
- [ ] Login → ana ekran → varlık ekle → fiyat çek → performans grafiği
- [ ] Logout → Login → aynı veri geliyor mu
- [ ] Ortak davet üret → ikinci hesapla kabul et → her iki tarafta görünüyor mu
- [ ] Push bildirim geliyor mu (gerçek cihazda — emülatörde FCM token alır ama bildirim deliveri için Firebase config doğru olmalı)
- [ ] **Hesap silme:** test hesabı → Settings → Hesabımı Sil → şifre → 30 sn içinde tamamlandı mı? Supabase'de gerçekten silindi mi?

### 7.2 Hata Senaryoları
- [ ] İnternet kapalıyken Login → "İnternet bağlantını kontrol et" mesajı çıkıyor mu (raw SocketException değil)
- [ ] Yanlış şifre ile login → "E-posta veya şifre hatalı"
- [ ] Yanlış şifre ile hesap sil → "Şifre hatalı"
- [ ] Zayıf internette refreshPrices → 15 sn sonra timeout, donmuyor
- [ ] Boş portföy → boş state ekranı, crash yok
- [ ] Yeni kayıt olunca onay kutusunu işaretlemeden submit → 3 farklı kırmızı uyarı çıkıyor mu

### 7.3 UI Testleri
- [ ] Splash → loading → ana ekran geçişleri akıcı mı
- [ ] Pie chart'a tıkla → kategori filtresi çalışıyor mu
- [ ] Dark theme her ekranda tutarlı mı
- [ ] Tüm modal/dialog'lar geri tuşuyla kapanıyor mu

### 7.4 Release Build Testi

Debug build her zaman çalışır, asıl test **release** build:

```bash
flutter build apk --release
# APK'yı cihaza yükle
adb install build/app/outputs/flutter-apk/app-release.apk
```

ProGuard/R8 sonrası kırılan bir şey varsa burada görünür (Reflection kullanan paketler vs.). Hata olursa `proguard-rules.pro`'ya keep rule ekleriz.

---

## 📋 ÖZET — Şu sıra ile ilerle

**Bu hafta:**
1. Domain al + email kur (1.1, 1.2) → ~1 saat
2. Tüzel kişilik kararı + avukatla 1 saat konuş (2.1, 2.3) → 1-2 gün
3. Hukuki placeholder'ları doldur (2.2) → 2 saat
4. Release keystore üret + yedekle (4.1-4.3) → 1 saat

**Önümüzdeki hafta:**
5. Web sitesi setup (3) → 1 gün
6. Supabase deploy (5) → 1 saat
7. Play Console hesap + listing (6.1-6.3) → 1 gün
8. Manuel test (7) → 4 saat

**3. hafta:**
9. Internal testing → tester feedback'i topla
10. Crashlytics ekleyelim mi karar ver (önerim: evet)
11. Production rollout

---

## ❓ ŞU AN BANA SORMAN GEREKENLER

Bir karara varman gerekirse aşağıdakileri net söyle, ona göre kod ve dokümanları güncelleyeyim:

1. **Domain:** `sandik.app` mı, başka bir şey mi? (URL'leri kodda + 9 hukuki belgede tek seferde değiştiririm)
2. **İletişim e-posta:** Hangi adres? (Belgelerde 3-4 yerde geçiyor)
3. **Tüzel kişilik:** Bireysel mi, şirket mi? (KVKK Aydınlatma Metni'nin tonu değişir)
4. **Faz 1'den kalan UI işleri:** Şu an sıradakiler — hangisinden devam edelim:
   - **Adaptive icon** (~3 saat) — Android 8+ launcher'da daha güzel görünür
   - **Onboarding** (yeni kullanıcıya 3-step tutorial) (~2 gün)
   - **"Verilerimi İndir" JSON export** (GDPR portability hakkı, ~1 gün)
   - **Firebase Crashlytics** entegrasyonu (~4 saat)
   - **Settings'e tema toggle / bildirim toggle** (~3 saat)

Şimdi söyleyebileceğin en yararlı şey: **1, 2, 3 numaralı kararlar.** Onlar olunca placeholder'ları silip tek bir commit ile her şeyi gerçek değerlerle güncellerim.


---

## 📹 Anlatımlı önizleme videosu — yükleme ÖNCESİ iki doğrulama (2026-09-17)

**Güncel teslim (2026-09-18):** `store_listing/preview_video/brag-output-2026-09-18-store/brag.mp4`
(aynısı `out/sandik_preview_iphone_aciklamali.mp4`) — seslendirmesiz, açıklamalı; 886×1920,
30 fps, H.264 11 Mbps, AAC 256k, 28,0 sn. Seslendirme olmadığı için aşağıdaki **2. madde bu
sürüm için geçerli değil**; yalnızca müzik lisansı (1) kaldı. Anlatımlı sürüm
(`brag-output/brag.mp4`) yedek olarak duruyor; onu yüklersen 2. madde de gerekir. Apple 2.3.9 "haklar sende"
diyor; iki ses kaynağının hakkı **senin elinle** doğrulanmalı:

1. **Müzik** — ✅ **DOĞRULANDI (2026-09-18):** ende.app tüm parçaları CC BY 4.0 ile
   dağıtıyor, ticari kullanım açıkça serbest, atıf yazar tarafından isteğe bağlı
   bırakılmış, ücret yok. Ayrıntı ve iki yasak (Spotify'a kendi şarkın gibi yükleme,
   Content ID'ye kaydetme): `store_listing/preview_video/SES_LISANS.md`. Yapman
   gereken tek şey isteğe bağlı: oradaki atıf satırını Hakkında/Lisanslar ekranına
   veya mağaza açıklamasına koy.
2. **Anlatım** — edge-tts (Microsoft Edge çevrimiçi neural TTS,
   `tr-TR-AhmetNeural`). Ticari kullanım için Azure Speech'in resmi hizmeti
   önerilir (aynı ses, ücretli ama lisanslı). Kabul etmiyorsan
   `scripts/prep_media.py` içindeki komutla Azure'dan üretilen mp3'leri
   `assets/vo/` altına koy, betiği çalıştır, yeniden render et.

Kalıcı iyileştirme (isteğe bağlı): kayıt hâlâ gerçek hesapla; "Test" ortak adı
videoda "Ayşe" maskesiyle örtülü. Demo hesapla yeniden çekim
(`CEKIM_SENARYOSU.md` §2) maskeyi gereksiz kılar.

## 🔎 ASO — App Store Connect'e girilecekler (2026-09-20)

Metinler, ölçüm ve gerekçe: `store_listing/ios/ASO_2026_09.md`. Sıra:

- [ ] Localizations → **Turkish** ekle, Primary Language = Turkish
- [ ] Ad: `Sandık: Portföy & Hisse Takibi` · Alt başlık: `Fon, Altın, Temettü, Enflasyon` (1.1.5 sürümüyle yayınlanır)
- [ ] Keyword TR: `sandik,borsa,bist,yatırım,döviz,dolar,kur,tefas,kâr,zarar,tüfe,reel,getiri,birikim,varlık,gümüş`
- [ ] Keyword EN (U.S.): `portfoy,hisse takip,fon takip,kar zarar,reel getiri,tufe,gram altin,ons,borsa,yatirim,net worth`
- [ ] Tanıtım metni (aylık, TÜFE'den sonra) + açıklama ikinci satırına "enflasyonu geçip geçmediğini"
- [ ] Önizleme videosu yükle (`brag-output-2026-09-18-store/brag.mp4`)
- [ ] Apple Search Ads marka kampanyası: `sandık` `sandik` `sandık portföy` (namesake "Sandık" uygulaması 30 Ağustos'ta çıktı, 3 puanla)
- [ ] In-App Event "Enflasyon günü" (her ayın 3'ü, 14 gün önce planla)
- [ ] 2 hafta sonra `python tool/aso_siralama.py` → ölçüm defterine yaz

## 📈 Kurulum büyüme planı (2026-09-18)

Plan ve haftalık ölçüm: `docs/KURULUM_BUYUME_PLANI_2026_09.md`, sıralama betiği
`python tool/aso_siralama.py`. Elden yapılacak ilk adımlar (Faz 0, kod yok):

- [ ] App Store Connect → Localizations → **Turkish** ekle; Türkçe metni oraya, `en-US/` metnini İngilizce alana taşı (şu an sayfa "Diller: İngilizce" gösteriyor, ikinci keyword alanı boş)
- [ ] Subtitle: `Hisse, Fon, Altın Takibi`
- [ ] Apple Search Ads marka kampanyası, exact match `sandık` / `sandik` / `sandık portföy` — "sandık" aramasında görünmemenin tek anında çözümü
- [ ] Play Console başlığı `store_listing/tr-TR/title.txt` ile aynı mı kontrol et

## ⭐ Mağaza değerlendirme istemi (2026-09-18) — kod bitti, iki elle iş

Kodda varsayılanlar açık; bunlar yalnızca **uzaktan kapatabilmek** için:

- [ ] Firebase Console → Remote Config → iki boolean parametre ekle:
  `review_prompt_enabled` = true (tamamen kapatır),
  `review_prompt_soft_gate` = true. **Play incelemesi "karttan önce soru
  sormayın" der ve takılırsanız** `soft_gate`'i false yap → ön soru atlanır,
  doğrudan sistem puan kartı açılır; yayın gerekmez.
- [ ] Gerçek cihazda dene (emülatörde Play Store yok → mağaza sayfasına
  düşer): Ayarlar → **sandık'ı değerlendir** satırı mağazayı açmalı.
  Otomatik istemi görmek için kurulumdan ≥3 gün ve ≥3 aktif gün gerekir;
  hemen görmek istersen `ReviewPromptService.instance.sifirla()` yetmez,
  `retention_*` sayaçları da gerekir — TestFlight'ta doğal akışla bekle.
- Ölçüm: Analytics `review_prompt` olayı, `action` = shown/later/feedback/review,
  `moment` = kilometreTasi/paylasim/topluEkleme/settings. Hangi anın puana
  dönüştüğü buradan okunur; dönüşmeyen an kaldırılır.

## 📣 Reklam paketi hazır — yükleme sende (2026-09-19)

`store_listing/reklam/out/`: üç video (Reels 9:16 15 sn · kare 1:1 12 sn ·
YouTube bumper 16:9 6 sn) + beş görsel (kare enflasyon/altın/ortak, hikâye,
1600×900 banner). Kararlar `store_listing/reklam/README.md`.

- [ ] Instagram/TikTok/Shorts'a Reel'i yükle; gönderi metnine *"Örnek portföy;
  yatırım tavsiyesi değildir."* satırını ekle (görsellerdeki getiri demo).
- [ ] X / LinkedIn profil başlığı: `sandik_banner_1600x900.png`.
- [ ] Apple Search Ads "Custom Product Page" için kare görseller kullanılabilir;
  marka kampanyası (KURULUM_BUYUME_PLANI §Faz 0) ile birlikte aç.
- [ ] Android Play'e çıkınca `src/reklam/ui.tsx` → `StoreLine` metnini
  "App Store ve Google Play'de" yap, `node scripts/render_reklam.mjs` ile yeniden üret.
- Müzik CC BY 4.0 (ende.app), atıf isteğe bağlı — `SES_LISANS.md`.
