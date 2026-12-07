#!/usr/bin/env python3
# -*- coding: utf-8 -*-
"""
App Store / Play Store ekran görüntüsü üretici.

Ham ekran görüntülerini (iPhone 12 mini, 1080x2340) alır; telefon çerçevesi
içine yerleştirip üstüne başlık metni ekler ve mağazanın istediği boyutlarda
çıktı üretir.

Kullanım:
    python build_screenshots.py

Girdi : screenshots/raw/NN_ad.png      (set A — varsayılan)
        screenshots/raw_v2/NN_ad.jpeg  (set B — `--v2`)
        screenshots/raw_v3/NN_ad.jpg   (set C — `--v3`)
        screenshots/raw_v4/NN_ad.png   (set D — `--v4`, GÜNCEL)

Çıktı, mağaza başına ayrı klasöre:
    android/screenshots/<set>/1080x1920/   → Play Console
    ios/screenshots/<set>/1242x2688/       → App Store (6.5")
    ios/screenshots/<set>/1284x2778/       → App Store (6.7")

Play en fazla 2:1 orana izin verir; App Store boyutları (2,16:1) bu
sınırın dışında kalır — bu yüzden ayrı bir 16:9 hedefi ve ayrı klasör var.

Font: assets/fonts/ altındaki DM Sans — uygulamanın kendi yazı tipi,
marka tutarlılığı için.
"""

import os
import sys

from PIL import Image, ImageDraw, ImageFilter, ImageFont

# Windows konsolu (cp1254) Türkçe karakterleri basamıyor ve script'i
# UnicodeEncodeError ile düşürüyor. Çıktıyı UTF-8'e zorla.
if hasattr(sys.stdout, "reconfigure"):
    sys.stdout.reconfigure(encoding="utf-8", errors="replace")

HERE = os.path.dirname(os.path.abspath(__file__))
ROOT = os.path.dirname(HERE)
RAW = os.path.join(HERE, "screenshots", "raw")

# Çıktı mağaza başına ayrılır: android/ ve ios/. Play ile App Store'un
# kabul ettiği en-boy oranları farklı (aşağıdaki TARGETS notuna bak) ve
# Console'a yüklerken "bu boyut hangi mağazanın" sorusu doğmasın diye
# aynı koşuda ikisi de kendi klasörüne yazılır.
ANDROID_OUT = os.path.join(HERE, "android", "screenshots")
IOS_OUT = os.path.join(HERE, "ios", "screenshots")

# İkinci set (2026-09-07): takip listesi + sinyal + canlı etkinlik + yarış.
# Ayrı klasör, çünkü birinci set BAŞKA bir portföye ait — ikisini tek
# galeride karıştırmak "aynı portföy tüm karelerde" kuralını bozar
# (bkz. raw/BURAYA_KOYUN.txt).
RAW_V2 = os.path.join(HERE, "screenshots", "raw_v2")

# Üçüncü set (2026-09-16): ÖNİZLEME VİDEOSUNUN kaydından çıkarıldı.
#
# Neden yeni set: set A/B ham kareleri Ağustos–Eylül başından ve o gün
# uygulamada olmayan şeyler var (ekran adları değişti, mevduat kaldırıldı).
# Daha önemlisi: TÜFE/reel getiri yüzeyleri o karelerde ya yok ya hatalı
# hesaplanmış hâlde — ürünün en ayırt edici iddiası galeride görünmüyordu.
#
# Kaynak preview_video/public/shots/kayit.mov (1126×2436, 60 fps). Video
# için zaten saniye saniye taranmış ve her karenin ne gösterdiği
# doğrulanmıştı; aynı kareler burada tam çözünürlükte tekrar kullanılıyor.
# Tek kaynak olması şu garantiyi veriyor: galeri ile video AYNI portföyü
# gösteriyor, rakamlar tutuyor.
RAW_V3 = os.path.join(HERE, "screenshots", "raw_v3")

# Dördüncü set (2026-10-11): gerçek cihazdan, GÜNCEL arayüzle.
#
# Set C'nin kareleri Eylül arayüzünü gösteriyor (Grafik/Özet sekmeli
# Performans, eski ana ekran, başlıkta çıkış düğmesi); o yüzeyler artık
# öyle değil. Mağaza görseli uygulamanın bugünkü hâlini göstermeli.
# Portföy aynı demo portföy (DEMO_PORTFOY.md — Çeyrek Altın 20, DLY 32.000,
# KCHOL 620) + kripto; tutarlar 11.10.2026 fiyatlarıyla (₺874.835).
RAW_V4 = os.path.join(HERE, "screenshots", "raw_v4")

FONT_BOLD = os.path.join(ROOT, "assets", "fonts", "DMSans-Bold.ttf")
FONT_MED = os.path.join(ROOT, "assets", "fonts", "DMSans-Medium.ttf")

# sandık paleti — lib/theme/sandik.dart ile aynı
BG_TOP = (10, 30, 21)      # koyu yeşil, marka zemini
BG_BOTTOM = (6, 18, 13)
AMBER = (245, 166, 35)
TEXT = (255, 255, 255)
SUBTLE = (255, 255, 255, 150)
# Ölçüldü: ortak sekmesindeki pasif etiket rengi (soluk gri-yeşil).
TAB_GREY = (108, 120, 115)

# Çıktı boyutları.
#   1242x2688 / 1284x2778 → App Store Connect (6.5" / 6.7")
#   1080x1920             → Google Play telefon
#
# Play'in App Store'dan ayrıldığı yer: en-boy oranı en fazla 2:1 olabilir
# (uzun kenar, kısa kenarın iki katından fazla olamaz) ve her kenar
# 320-3840 px arasında kalmalı. App Store boyutları 2,16:1 olduğu için
# Play yüklemede reddeder — o yüzden ayrı bir 16:9 hedefi var.
# (genişlik, yükseklik, hangi mağaza) — mağaza etiketi çıktının hangi
# klasöre yazılacağını belirler. Boyutu mağazasından ayırmak eski bir
# hata kaynağıydı: 2,16:1 App Store kareleri Play'e yüklenince reddedilir.
#
# 2026-10-11: ASC ekran bölümlerini ayırıyor ve her bölüm yalnız kendi
# boyutlarını kabul ediyor — 6.1"/6.3" bölümü 1284x2778'i reddetti
# ("supported sizes: 1179x2556, 1206x2622"). 6.3" ve en büyük 6.9" eklendi;
# ASC küçük ekranları büyükten ölçekleyebilir ama bölüm boş kalınca
# hangisinin istendiği sürüme göre değişiyor, hepsi hazır dursun.
TARGETS = [
    (1320, 2868, "ios"),   # 6.9"
    (1206, 2622, "ios"),   # 6.3" (6.1"/6.3" bölümü)
    (1242, 2688, "ios"),   # 6.5"
    (1284, 2778, "ios"),   # 6.5" (eski 6.7")
    (1080, 1920, "android"),
]

# Ham görüntünün üstünden kırpılacak oran (durum çubuğu). 0 = kırpma yok.
# Ekran görüntülerinde saat/pil görünmesini istemiyorsanız 0.035 deneyin.
CROP_TOP = 0.0

# ── Gerçek isimlerin üzerine sahte isim yazma ─────────────────────────────
#
# Yarış/ortak ekranlarında gerçek kullanıcı adları görünür; mağaza görseline
# gerçek kişi adı gitmemeli. Burada tanımlanan bölgeler ham görüntü
# üzerinde ORANSAL koordinatlarla (0-1 arası) belirtilir, böylece farklı
# çözünürlükte de aynı yere denk gelir.
#
# Format:
#   "01": [ (x, y, genişlik, yükseklik, "yeni metin"), ... ]
#
# Koordinatları bulmak için:
#   python build_screenshots.py --grid
# komutu ham görüntülerin üzerine ızgara çizip scratch klasörüne kaydeder.
REDACTIONS = {
    # Ortak sekmesindeki gerçek ad ("sila") — segment kontrolünün sağ
    # üçte biri. Satır konumu ekrana göre değiştiği için her kare ayrı.
    # Ölçüm: segment şeridi 01=0.489-0.538, 02=0.143-0.190,
    # 03/04/05=0.164-0.213. Yama şeridin iç yüksekliğini kaplar.
    "01": [(0.660, 0.4955, 0.245, 0.0360, "Ayşe", "c", 0.0111, TAB_GREY)],
    "02": [(0.660, 0.1495, 0.245, 0.0345, "Ayşe", "c", 0.0111, TAB_GREY)],
    "03": [(0.660, 0.1710, 0.245, 0.0360, "Ayşe", "c", 0.0111, TAB_GREY)],
    "04": [(0.660, 0.1710, 0.245, 0.0360, "Ayşe", "c", 0.0111, TAB_GREY)],
    "05": [(0.660, 0.1710, 0.245, 0.0360, "Ayşe", "c", 0.0111, TAB_GREY)],
    # Yarış sıralaması — iki gerçek ad + üstteki iOS sistem bildirimi
    "06": [
        (0.120, 0.040, 0.790, 0.058, ""),           # "Arkaya Dokunma" bildirimi
        # Ölçüm: 1. satır ismi 0.217-0.504, LİDER rozeti 0.541-0.599.
        # Yama 0.51'de biter — rozet korunur (kişisel veri değil, bilgi verici).
        (0.212, 0.2415, 0.298, 0.0290, "Ayşe K. (sen)"),
        (0.212, 0.3465, 0.230, 0.0280, "Mehmet D."),
    ],
}

# Sıra → (başlık, alt satır). SCREENSHOT_PLAN.md ile birebir aynı sıra.
# Alt satır None ise yalnızca başlık çizilir.
CAPTIONS = {
    "01": ("Tüm yatırımların\ntek ekranda", "Hisse, fon, döviz, altın"),
    "02": ("Zaman içinde\nne kazandın, gör", "Gün, ay, yıl bazında getiri"),
    # Bu kare kaydırma aksiyonlarını gösteriyor (Ekle / Çıkar / Temettü) —
    # komisyon kırılımını değil. Başlık kareyle uyumlu olmalı.
    "03": ("Temettünü de\nkaydet", "Kaydır: ekle, çıkar, temettü gir"),
    "04": ("Ağırlığın nerede,\ntek bakışta", "Dağılımını dengede tut"),
    "05": ("Eşinle, ortağınla\naynı portföy", "Herkesin katkısı ayrı hesaplanır"),
    "06": ("İstersen sıralamada\nyerini gör", "Anonim — tutar paylaşılmaz"),
    "07": ("Her varlığın\nkendi hikâyesi", "Alış çizgisi, dönem değişimi, MA20"),
}


# ══ İKİNCİ SET ═══════════════════════════════════════════════════════════
#
# Sıra "en güçlü iddia önce" (SCREENSHOT_PLAN.md): mağaza listesinde
# yalnızca ilk iki kare görünür, gerisi ancak galeriyi kaydıranlara.
#
# 01 dağılım      → kategori beklentisini karşılar, "bu benim aradığım şey"
# 02 karşılaştırma→ rakiplerden ayrışılan yer: portföyün vs endeks
# 03 vurgulu çizgi→ aynı ekranın etkileşimi (dokun, izole et)
# 04 takip listesi→ sahip olmadığını da izle
# 05 sinyal       → teknik gösterge; yasal ibare şart (Play Financial)
# 06 sinyal ayarı → kullanıcı kontrolü, "spam değil" mesajı
# 07 canlı etkinlik→ iOS'a özgü, kilit ekranı — güçlü farklılaştırıcı
# 08 yarış        → sosyal kanca, anonimlik vurgulu
CAPTIONS_V2 = {
    "01": ("Nerede ne kadar\nvarlığın var", "Döviz, altın, fon, hisse — tek dağılım"),
    "02": ("Portföyün endeksi\ngeçiyor mu?", "Kendi çizgin, BIST 100 ile yan yana"),
    "03": ("Dokun, tek çizgiyi\nöne çıkar", "Kalabalık grafikte kaybolma"),
    "04": ("Almadığın varlığı\nda izle", "Takip listesi portföyüne karışmaz"),
    "05": ("Teknik göstergeler\nsenin için okundu", "RSI, MACD, Bollinger — sade özet"),
    "06": ("Bildirimi sen\nayarla", "Sıklık ve gösterge seçimi sende"),
    "07": ("Kilit ekranında\ncanlı takip", "Uygulamayı açmadan gün içi durum"),
    "08": ("İstersen sıralamada\nyerini gör", "Anonim — kimsenin varlığı görünmez"),
}

# Ölçülmüş maskeleme bölgeleri (oransal, ızgarayla saptandı).
# Kural: gerçek kişi adı ve gerçek portföy tutarı mağaza görseline GİTMEZ.
REDACTIONS_V2 = {
    # Gerçek portföy toplamı (₺2.336.387). Tutar kişisel finansal veridir;
    # ayrıca mağaza görselinde abartılı rakam güven kırar.
    "01": [(0.300, 0.3660, 0.400, 0.0330, "₺184.250", "c", 0.0210,
            (61, 47, 30))],
    # iOS "Arkaya Dokunma" erişilebilirlik bildirimi ekran başlığını
    # kapatıyor; yamanın üstüne ekranın kendi başlığı yazılır.
    "05": [(0.150, 0.0455, 0.720, 0.0640, "Karşılaştır", "c", 0.0150,
            (26, 47, 38))],
    # Yarış: gerçek ad + amatör duran "Test Account".
    # LİDER rozeti 0.42'de başlıyor — yama 0.40'ta biter, rozet korunur.
    # Yamanın orijinal metnin TAMAMINI örtmesi şart: ilk denemede kutu
    # kısa kaldı ve harflerin alt kuyrukları ("y", "ç") ile satırın sağ
    # kalanı sızdı — okunabilir bir gerçek ad, maskelenmemiş sayılır.
    "08": [
        (0.205, 0.2320, 0.205, 0.0370, "Ayşe K.", "l", 0.0150, (26, 47, 38)),
        (0.205, 0.3240, 0.380, 0.0400, "Sen", "l", 0.0165, (26, 47, 38)),
    ],
}


# ══ ÜÇÜNCÜ SET ═══════════════════════════════════════════════════════════
#
# Sıra: EN GÜÇLÜ İDDİA ÖNCE (SCREENSHOT_PLAN.md ilkesi).
#
# Mağaza arama listesinde yalnızca ilk iki kare görünür; kullanıcı
# açıklamayı okumadan karar verir. Bu yüzden 1 ve 2, ürünün rakiplerde
# OLMAYAN şeyini söylemeli.
#
# sandık'ın ayırt edici iddiası TÜFE'ye göre reel getiri. Türkiye'de
# portföy uygulaması bol; "enflasyonu geçtin mi" sorusunu yanıtlayan yok
# denecek kadar az. Kullanıcının gerçek sorusu "param arttı mı" değil,
# "param eridi mi".
#
#  01 ana ekran   → toplam + ENFLASYON ROZETİ. Tek karede vaat.
#  02 reel getiri → iddianın rakamla kanıtı: nominal, TÜFE, puan farkı
#  03 nereden geldi→ katkı ile piyasayı AYIRIYOR — kimse bunu yapmıyor
#  04 portföy      → kategori beklentisi: karışık türler, tek liste
#  05 grafik       → "ciddi araç" izlenimi + etkileşim (crosshair)
#  06 dağılım      → renk çeşitliliği, galeriyi kaydırmayı teşvik eder
#  07 paylaşım     → sosyal kanca; kartta TUTAR YOK, yalnızca yüzde
#  08 birlikte     → ortak portföy, rakiplerde seyrek
CAPTIONS_V3 = {
    "01": ("Enflasyonu\ngeçtin mi?", "Portföyün TÜFE ile yan yana"),
    "02": ("Nominal değil,\nREEL getiri", "Nominal, TÜFE ve puan farkı ayrı ayrı"),
    "03": ("Katkın mı,\npiyasa mı?", "Yatırdığın para getiriye sayılmaz"),
    "04": ("Hisse, fon, altın,\ndöviz tek ekranda", "Hepsi tek toplamda, tek dağılımda"),
    "05": ("Zaman içinde\nne kazandın", "Dokun, o günün değerini gör"),
    "06": ("Ağırlığın nerede,\ntek bakışta", "Dilime dokun, o türü öne çıkar"),
    "07": ("Paylaş — ama\ntutarın sende kalsın", "Kartta yalnızca yüzde görünür"),
    "08": ("Eşinle, ortağınla\naynı portföy", "Herkesin katkısı ayrı hesaplanır"),
}

# Maskeleme — gerçek hesap adı mağaza görseline GİTMEZ (Apple 2.3.9).
#
# Kayıt kurgusal hesapla değil gerçek hesapla alındı: ortak seçicide
# "Birlikte / Ben / Test" yazıyor ve "Test" gerçek bir hesap adı.
# Segment şeridinin dikey konumu ekrana göre değişiyor, bu yüzden her
# kare ayrı ölçüldü (1126×2436 ham görüntü üzerinde).
#
# Tutarlara DOKUNULMUYOR: portföy demo değerlerinde (₺973.501) ve bu
# rakamlar uydurma değil, demo portföyün gerçek hesabı. Abartılı değil,
# mağaza görselinde inandırıcı duruyor.
REDACTIONS_V3 = {
    # ── Ekran kaydı göstergesi (kullanıcı bildirimi, 2026-09-17) ────────
    #
    # Durum çubuğunun SOL üstünde iOS'un kayıt rozeti duruyordu; kayıt 1'de
    # kırmızı yuvarlak, kayıt 2'de kırmızı zeminli saat. İkisi de videonun
    # /görselin ekran kaydı olduğunu ele veriyor ve mağaza sayfasında
    # amatör duruyor.
    #
    # Kırpmak yerine yama: CROP_TOP ile üstü kesmek kadrajı kaydırır ve
    # telefon çerçevesinin içi tuhaf görünür. Yalnızca sol üçte bir
    # örtülüp nötr bir saat yazılıyor; sağdaki sinyal/wifi/pil kalıyor —
    # onlar gerçek bir telefonun doğal parçası.
    #
    # "9:41" Apple'ın kendi tanıtım materyallerinin saati: nötr ve tanıdık.

    "01": [(0.000, 0.0060, 0.340, 0.0390, "9:41", "c", 0.0125, TEXT),
           (0.655, 0.6540, 0.250, 0.0420, "Ayşe", "c", 0.0120, TAB_GREY)],
    "02": [(0.000, 0.0060, 0.340, 0.0390, "9:41", "c", 0.0125, TEXT)],
    "03": [(0.000, 0.0060, 0.340, 0.0390, "9:41", "c", 0.0125, TEXT),
           (0.655, 0.1270, 0.250, 0.0420, "Ayşe", "c", 0.0120, TAB_GREY)],
    "04": [(0.000, 0.0060, 0.340, 0.0390, "9:41", "c", 0.0125, TEXT)],
    "05": [(0.000, 0.0060, 0.340, 0.0390, "9:41", "c", 0.0125, TEXT),
           (0.655, 0.1370, 0.250, 0.0420, "Ayşe", "c", 0.0120, TAB_GREY)],
    "06": [(0.000, 0.0060, 0.340, 0.0390, "9:41", "c", 0.0125, TEXT)],
    "07": [(0.000, 0.0060, 0.340, 0.0390, "9:41", "c", 0.0125, TEXT)],
    "08": [(0.000, 0.0060, 0.340, 0.0390, "9:41", "c", 0.0125, TEXT),
           (0.655, 0.2350, 0.250, 0.0420, "Ayşe", "c", 0.0120, TAB_GREY)],
}


# ══ DÖRDÜNCÜ SET ═════════════════════════════════════════════════════════
#
# Sıra yine EN GÜÇLÜ İDDİA ÖNCE; Play en fazla 8 telefon görseli alır,
# set bu yüzden 8 karede tutuldu (App Store'da 10'a kadar yer var).
#
#  01 ana       → ENFLASYON — ürünün ayırt edici iddiası. Set C'den taşındı
#                 (kullanıcı kararı 2026-10-11): yeni ana ekran Pazar çekildi
#                 (kırmızı "Geriledi", "100 liran bugün 100 lira" — TÜFE ile
#                 başa baş), eskisi "31,49 puan enflasyonun önündesin" diyor.
#                 Bedeli: eski arayüz ve başka toplam (₺973.501 — 04'te
#                 ₺874.835). Sayı yamalanmaz; yeşil bir hafta içi günü
#                 yeniden çekilince değiştir.
#  02 getiri    → "paranın getirisi": yeni alımı getiriden ayırıyor
#  03 mum       → mum + EMA50/200 + log (#175 ile herkese açık) — "ciddi araç"
#  04 portföy   → kategori beklentisi: beş tür (kripto dahil) tek dağılımda.
#                 01'in hemen yanına KONMAZ: iki farklı toplam (₺973.501 /
#                 ₺874.835) aramada yan yana görünürdü. İlk üç karede tek
#                 toplam rakamı kalsın diye 4'te.
#  05 takip     → sahip olmadığını portföyünle aynı grafikte kıyasla
#  06 alarm     → hedef fiyat alarmı, kısayollarıyla
#  07 masraf    → komisyon/stopaj/BSMV şeffaflığı (SCREENSHOT_PLAN #3)
#  08 paylaşım  → set C'den taşındı: kartta tutar YOK, toplam çelişmez
#
# ASO denetimi (aso skill, 2026-10-11) sırayı değiştirdi: aramada yalnız
# ilk 3 kare görünür ve kullanıcıların ~%90'ı 3. kareden öteye kaydırmaz;
# enflasyon 6. sırada gömülüydü. App Store'da video 1. yuvayı alır, aramada
# video + 01 + 02 görünür. Başlıklar 2025'ten beri Apple'da dizinleniyor —
# alt satırlara aranan kelimeler (takip listesi, fiyat alarmı) girdi.
#
# Set C'nin 02–05 ve 08'i taşınmadı: eski arayüz + başka toplam (₺973.501);
# yeni karelerin karşılığını eski hâliyle gösterirlerdi.
# 2026-12-07 (görünürlük turu, yasin "hepsini yap"): aramada görünen ilk
# karelerin alt satırları "… takibi" sorgularını taşır (portföy takibi,
# hisse takibi); başlıklar fayda olarak kalır. Apple'ın görsel metnini
# dizinlediği resmî değil, zararı da yok: alt satır yine anlamı söyler.
CAPTIONS_V4 = {
    "01": ("Enflasyonu\ngeçtin mi?", "Portföy takibi, TÜFE ile yan yana"),
    "02": ("Paran gerçekte\nne kazandırdı?", "Yeni alımın getiriye sayılmaz"),
    # 2026-11-10: aramada görünen ilk üç kareden biri; başlık özelliği
    # ("Mum grafik, EMA50 ve EMA200") değil faydayı söyler, özellik adı
    # alt satıra indi (Apple başlık metnini de indeksliyor, kelimeler kalır).
    "03": ("Trendi tek\nbakışta gör", "Hisse takibi: mum, EMA50 ve EMA200"),
    "04": ("Hisse, fon, altın,\ndöviz, kripto", "Hepsinin takibi tek toplamda"),
    "05": ("Almadığın varlığı\nda izle", "Takip listesi, portföyünle aynı grafikte"),
    "06": ("Hedef fiyata\ngelince haber al", "Fiyat alarmı: kendi hedefin ya da %5, %10"),
    "07": ("Komisyon, stopaj,\nBSMV açık açık", "Her masraf kalemi açıklamasıyla"),
    "08": CAPTIONS_V3["07"],
}

# Durum çubuğuna dokunulmuyor: set C'deki kayıt rozeti burada yok, saat
# (17:27–17:31) gerçek bir telefonun doğal parçası. "9:41" yaması SF Pro
# yerine DM Sans ile yazılacağı için gözle belli olurdu.
REDACTIONS_V4 = {
    # Ortak seçicide gerçek test hesabının adı ("TestUser") — set C'deki
    # gibi "Ayşe". Ölçüm (1125×2436): segment iç zemini y 0.209–0.254,
    # etiket 0.741–0.871 × 0.226–0.236, renk (155,167,165).
    "04": [(0.700, 0.2140, 0.210, 0.0350, "Ayşe", "c", 0.0098,
            (155, 167, 165))],
    "01": REDACTIONS_V3["01"],   # 9:41 + ortak seçicide "Ayşe"
    "08": REDACTIONS_V3["07"],
}


def gradient(size):
    """Dikey degrade zemin."""
    w, h = size
    base = Image.new("RGB", (1, h))
    px = base.load()
    for y in range(h):
        t = y / max(h - 1, 1)
        px[0, y] = tuple(
            int(BG_TOP[i] + (BG_BOTTOM[i] - BG_TOP[i]) * t) for i in range(3)
        )
    return base.resize((w, h), Image.BILINEAR)


def rounded_mask(size, radius):
    m = Image.new("L", size, 0)
    ImageDraw.Draw(m).rounded_rectangle([(0, 0), (size[0] - 1, size[1] - 1)],
                                        radius=radius, fill=255)
    return m


def fit_font(path, text, max_w, start, draw, min_size=28):
    """Metin max_w'ye sığana kadar punto düşürür."""
    size = start
    while size > min_size:
        f = ImageFont.truetype(path, size)
        widest = max(
            draw.textbbox((0, 0), line, font=f)[2] for line in text.split("\n")
        )
        if widest <= max_w:
            return f
        size -= 2
    return ImageFont.truetype(path, min_size)


def sample_bg(img, box):
    """Maskelenecek alanın zemin rengini çevresinden örnekler.

    Tek noktadan renk almak yamanın sınırını belli ediyordu (zemin hafif
    degradeli). Bunun yerine kutunun üst ve alt kenarından medyan alınır —
    yama çevreye karışır.
    """
    x, y, w, h = box
    px = img.load()
    samples = []
    for sy in (max(0, y - 3), min(img.height - 1, y + h + 2)):
        for i in range(1, 10):
            sx = min(img.width - 1, x + w * i // 10)
            samples.append(px[sx, sy])
    if not samples:
        return (0, 0, 0)
    samples.sort(key=sum)
    return samples[len(samples) // 2]


def apply_redactions(shot, key, table=None):
    """Gerçek isimleri sahte olanlarla değiştirir.

    Koordinatlar oransaldır; ham görüntünün çözünürlüğü değişse de
    aynı yere denk gelir.

    `table` verilmezse birinci setin tablosu kullanılır (geriye dönük
    uyumluluk); ikinci set kendi tablosunu geçirir.
    """
    spec = (REDACTIONS if table is None else table).get(key)
    if not spec:
        return shot

    draw = ImageDraw.Draw(shot)
    for item in spec:
        rx, ry, rw, rh, text = item[:5]
        # 6. eleman verilirse hizalama: "c" ortalı (sekme etiketi),
        # varsayılan sola dayalı (liste satırı).
        align = item[5] if len(item) > 5 else "l"

        x = int(rx * shot.width)
        y = int(ry * shot.height)
        w = int(rw * shot.width)
        h = int(rh * shot.height)

        draw.rectangle([(x, y), (x + w, y + h)],
                       fill=sample_bg(shot, (x, y, w, h)))

        if not text:
            continue

        # 7. eleman: metin yüksekliği (ham görüntü oranı). Verilmezse
        # yama yüksekliğinin yarısı. Orijinal metnin punto ve rengiyle
        # eşleşmezse yama gözle belli olur — ölçüp geçmek gerekir.
        cap_h = item[6] if len(item) > 6 else rh * 0.5
        colour = item[7] if len(item) > 7 else TEXT

        size = max(10, int(cap_h * shot.height * 1.38))
        f = ImageFont.truetype(FONT_MED, size)

        # Dikey hizada `anchor` kullanılır, textbbox DEĞİL: Türkçe aksanlı
        # harfler ("ş", "ğ", "İ") bbox'ın üst kenarını yukarı taşıyor ve
        # metin yamanın içinde yukarı kayıyordu. "m" (middle baseline)
        # yazı tipinin kendi metriğine dayanır, harflere göre oynamaz.
        cy = y + h // 2
        bb = draw.textbbox((0, 0), text, font=f)
        tx = x + (w - (bb[2] - bb[0])) // 2 if align == "c" else x
        draw.text((tx, cy), text, font=f, fill=colour, anchor="lm")
    return shot


def write_grid_overlays():
    """Ham görüntülerin üzerine oransal ızgara çizer.

    REDACTIONS koordinatlarını gözle bulmak için: üretilen dosyada
    her çizginin yanında 0-1 arası oran yazar.
    """
    out_dir = os.path.join(HERE, "screenshots", "grid")
    os.makedirs(out_dir, exist_ok=True)

    src_dir = (RAW_V4 if "--v4" in sys.argv
               else RAW_V3 if "--v3" in sys.argv
               else RAW_V2 if "--v2" in sys.argv else RAW)
    for name in sorted(f for f in os.listdir(src_dir)
                       if f.lower().endswith((".png", ".jpg", ".jpeg"))):
        im = Image.open(os.path.join(src_dir, name)).convert("RGB")
        d = ImageDraw.Draw(im)
        f = ImageFont.truetype(FONT_MED, max(14, im.width // 55))

        for i in range(1, 20):
            t = i / 20
            yy = int(im.height * t)
            d.line([(0, yy), (im.width, yy)], fill=(255, 0, 128), width=1)
            d.text((6, yy + 2), "%.2f" % t, font=f, fill=(255, 0, 128))

        for i in range(1, 10):
            t = i / 10
            xx = int(im.width * t)
            d.line([(xx, 0), (xx, im.height)], fill=(0, 220, 255), width=1)
            d.text((xx + 3, 6), "%.1f" % t, font=f, fill=(0, 220, 255))

        im.save(os.path.join(out_dir, "grid_" + os.path.splitext(name)[0]
                             + ".png"))
        print("  + grid_%s" % name)

    print("\nIzgara dosyalari -> screenshots/grid/")


def compose(raw_path, caption, target, key=None, redactions=None):
    tw, th = target
    canvas = gradient(target).convert("RGB")
    draw = ImageDraw.Draw(canvas)

    title, subtitle = caption
    margin = int(tw * 0.08)
    text_w = tw - margin * 2

    # ── Başlık ────────────────────────────────────────────────────────────
    f_title = fit_font(FONT_BOLD, title, text_w, int(tw * 0.082), draw)
    f_sub = ImageFont.truetype(FONT_MED, int(tw * 0.038))

    y = int(th * 0.055)
    for line in title.split("\n"):
        bb = draw.textbbox((0, 0), line, font=f_title)
        draw.text(((tw - (bb[2] - bb[0])) / 2, y), line, font=f_title, fill=TEXT)
        y += int((bb[3] - bb[1]) * 1.45)

    if subtitle:
        y += int(th * 0.018)
        bb = draw.textbbox((0, 0), subtitle, font=f_sub)
        draw.text(((tw - (bb[2] - bb[0])) / 2, y), subtitle, font=f_sub,
                  fill=AMBER)
        y += (bb[3] - bb[1])

    # ── Telefon çerçevesi ─────────────────────────────────────────────────
    shot = Image.open(raw_path).convert("RGB")

    # Gerçek isimleri sahte olanlarla değiştir — kırpmadan ÖNCE, çünkü
    # REDACTIONS koordinatları kırpılmamış görüntüye göre tanımlı.
    if key:
        shot = apply_redactions(shot, key, redactions)

    # Ham görüntünün üstündeki durum çubuğu (saat/pil) mağaza görselinde
    # gereksiz; istenirse kırpılır. CROP_TOP oranı ham yüksekliğe göredir.
    if CROP_TOP:
        shot = shot.crop((0, int(shot.height * CROP_TOP), shot.width,
                          shot.height))

    top = y + int(th * 0.045)
    avail_h = th - top - int(th * 0.05)
    avail_w = tw - margin * 2

    scale = min(avail_w / shot.width, avail_h / shot.height)
    sw, sh = int(shot.width * scale), int(shot.height * scale)
    shot = shot.resize((sw, sh), Image.LANCZOS)

    radius = int(sw * 0.075)
    shot.putalpha(rounded_mask((sw, sh), radius))

    x = (tw - sw) // 2

    # Gölge — çerçeveyi zeminden ayırır
    shadow = Image.new("RGBA", (sw + 80, sh + 80), (0, 0, 0, 0))
    ImageDraw.Draw(shadow).rounded_rectangle(
        [(40, 46), (sw + 39, sh + 45)], radius=radius, fill=(0, 0, 0, 130)
    )
    shadow = shadow.filter(ImageFilter.GaussianBlur(26))
    canvas.paste(shadow, (x - 40, top - 40), shadow)

    # İnce amber kenarlık
    border = Image.new("RGBA", (sw, sh), (0, 0, 0, 0))
    ImageDraw.Draw(border).rounded_rectangle(
        [(0, 0), (sw - 1, sh - 1)], radius=radius,
        outline=AMBER + (90,), width=max(2, int(sw * 0.004))
    )

    canvas.paste(shot, (x, top), shot)
    canvas.paste(border, (x, top), border)

    return canvas


def kaydet(img, yol, deneme=8):
    """PNG'yi geçici dosyaya yazıp yerine koyar; kilitliyse yeniden dener.

    Windows Gezgini/Fotoğraflar açık klasördeki PNG'yi küçük resim için
    anlık kilitliyor ve doğrudan yazma `OSError 22` ile düşüyordu
    (2026-10-11) — koşu yarıda kalınca set yarı eski yarı yeni kalır.
    """
    import time

    gecici = yol + ".tmp"
    img.save(gecici, "PNG", optimize=True)
    for i in range(deneme):
        try:
            os.replace(gecici, yol)
            return
        except OSError:
            if i == deneme - 1:
                raise
            time.sleep(0.25 * (i + 1))


# ── Mağaza final klasörü ─────────────────────────────────────────────────
#
# Console'a yüklenecek HER ŞEY tek yerde (kullanıcı isteği 2026-10-11):
# dört set ve iki mağaza klasörü arasında "hangisi güncel" sorusu her
# yüklemede yeniden soruluyordu. Klasör set D koşusunun yan ürünüdür —
# elle kopyalanırsa set yeniden üretildiğinde sessizce eskir; bu yüzden
# her `--v4` koşusunda silinip baştan yazılır.
FINAL_OUT = os.path.join(HERE, "final")
FINAL_HEDEFLER = [
    # (kaynak, final altındaki klasör)
    (os.path.join(ANDROID_OUT, "set_d", "1080x1920"),
     os.path.join("google_play", "telefon_1080x1920")),
    (os.path.join(IOS_OUT, "set_d", "1320x2868"),
     os.path.join("app_store", "iphone_6.9_1320x2868")),
    (os.path.join(IOS_OUT, "set_d", "1206x2622"),
     os.path.join("app_store", "iphone_6.3_1206x2622")),
    (os.path.join(IOS_OUT, "set_d", "1284x2778"),
     os.path.join("app_store", "iphone_6.5_1284x2778")),
    (os.path.join(IOS_OUT, "set_d", "1242x2688"),
     os.path.join("app_store", "iphone_6.5_1242x2688")),
]
FINAL_GRAFIKLER = ["feature_graphic_1024x500.png", "icon_512.png"]

# Daha önce üretilmiş, ekran görüntüsü DIŞINDAKİ mağaza varlıkları
# (2026-10-11). Hepsi kendi hattının çıktısı; burada yalnızca toplanır.
#
# Önizleme videosu: açıklamalı mağaza sürümü (preview_video/README.md
# "GÜNCEL", 886×1920, 28,0 sn). 30 sn'lik `sandik_onizleme_30sn.mp4`
# ALINMADI: 30,06 sn — Apple'ın 15–30 sn sınırını aşıyor — ve "enflasyonun
# gerisindesin" mesajı galerideki 01 ("önündesin") ile çelişiyor.
# Play video dosyası almaz (YouTube bağlantısı ister), yalnız App Store.
FINAL_EK = [
    (os.path.join(HERE, "preview_video", "out",
                  "sandik_preview_iphone_aciklamali.mp4"),
     os.path.join("app_store", "onizleme_videosu",
                  "sandik_onizleme_886x1920_28sn.mp4")),
] + [
    (os.path.join(HERE, "ios", "in_app_events", f),
     os.path.join("app_store", "etkinlik_gorselleri", f))
    for f in ("enflasyon_gunu_kart_1920x1080.png",
              "enflasyon_gunu_detay_1080x1920.png",
              "yil_sonu_ozeti_kart_1920x1080.png",
              "yil_sonu_ozeti_detay_1080x1920.png")
] + [
    # Sürüm metinleri: kaynak kendi klasörlerinde, burada kopya.
    (os.path.join(HERE, kaynak), os.path.join("metinler", hedef))
    for kaynak, hedef in (
        ("ios/tr/description.txt", "app_store_tr_description.txt"),
        ("ios/en/description.txt", "app_store_en_description.txt"),
        ("ios/tr/promotional_text.txt", "app_store_tr_promotional_text.txt"),
        ("ios/en/promotional_text.txt", "app_store_en_promotional_text.txt"),
        ("ios/tr/whats_new.txt", "app_store_tr_whats_new.txt"),
        ("ios/en/whats_new.txt", "app_store_en_whats_new.txt"),
        ("tr-TR/whats_new.txt", "google_play_tr_whats_new.txt"),
        ("en-US/whats_new.txt", "google_play_en_whats_new.txt"),
    )
]


def topla_final():
    import shutil

    for _, alt in FINAL_HEDEFLER:
        shutil.rmtree(os.path.join(FINAL_OUT, alt), ignore_errors=True)
    for kaynak, alt in FINAL_HEDEFLER:
        hedef = os.path.join(FINAL_OUT, alt)
        os.makedirs(hedef, exist_ok=True)
        for f in sorted(os.listdir(kaynak)):
            shutil.copy2(os.path.join(kaynak, f), os.path.join(hedef, f))

    # Play grafikleri build_store_graphics.py'nin çıktısı; yoksa uyar,
    # durma — ekran görüntüleri yine de tamamdır.
    grafik_dir = os.path.join(HERE, "android", "graphics")
    play_dir = os.path.join(FINAL_OUT, "google_play")
    for g in FINAL_GRAFIKLER:
        src = os.path.join(grafik_dir, g)
        if os.path.exists(src):
            shutil.copy2(src, os.path.join(play_dir, g))
        else:
            print("  ! %s yok — python build_store_graphics.py" % g)

    for src, alt in FINAL_EK:
        hedef = os.path.join(FINAL_OUT, alt)
        if not os.path.exists(src):
            print("  ! %s yok, atlandı" % os.path.relpath(src, HERE))
            continue
        os.makedirs(os.path.dirname(hedef), exist_ok=True)
        # Video ~40 MB: değişmediyse yeniden kopyalama.
        if (os.path.exists(hedef)
                and os.path.getsize(hedef) == os.path.getsize(src)
                and os.path.getmtime(hedef) >= os.path.getmtime(src)):
            continue
        shutil.copy2(src, hedef)
    print("  final  -> %s" % FINAL_OUT)


def main():
    if not os.path.isdir(RAW):
        sys.exit("Ham görüntü klasörü yok: %s" % RAW)

    for missing in (FONT_BOLD, FONT_MED):
        if not os.path.exists(missing):
            sys.exit("Font bulunamadı: %s" % missing)

    if "--grid" in sys.argv:
        write_grid_overlays()
        return

    # İkinci set ayrı klasörden okunur ve ayrı SET adına yazılır.
    #
    # İki set BAŞKA portföylere ait; tek galeride karıştırmak "aynı
    # portföy tüm karelerde" tutarlılığını bozar. Bu yüzden set adı
    # çıktı yolunda kalır (set_a / set_b) — mağaza klasörü altında yan
    # yana dursalar da Console'a yalnızca biri yüklenir.
    # Üç set: varsayılan (A), --v2 (B), --v3 (C).
    #
    # Setler AYRI portföylere ait; tek galeride karıştırmak "aynı portföy
    # tüm karelerde" tutarlılığını bozar. Bu yüzden set adı çıktı yolunda
    # kalır ve Console'a yalnızca biri yüklenir.
    if "--v4" in sys.argv:
        src_dir, set_adi = RAW_V4, "set_d"
        captions, redactions = CAPTIONS_V4, REDACTIONS_V4
    elif "--v3" in sys.argv:
        src_dir, set_adi = RAW_V3, "set_c"
        captions, redactions = CAPTIONS_V3, REDACTIONS_V3
    elif "--v2" in sys.argv:
        src_dir, set_adi = RAW_V2, "set_b"
        captions, redactions = CAPTIONS_V2, REDACTIONS_V2
    else:
        src_dir, set_adi = RAW, "set_a"
        captions, redactions = CAPTIONS, REDACTIONS

    if not os.path.isdir(src_dir):
        sys.exit("Ham görüntü klasörü yok: %s" % src_dir)

    # PNG tercih edilir ama JPEG de kabul — WhatsApp/AirDrop ile taşınan
    # görüntüler JPEG gelir.
    files = sorted(f for f in os.listdir(src_dir)
                   if f.lower().endswith((".png", ".jpg", ".jpeg")))
    if not files:
        sys.exit(
            "%s boş.\n"
            "Ham ekran görüntülerini 01_*.png ... 06_*.png olarak koyun."
            % src_dir
        )

    made = 0
    for name in files:
        key = name[:2]
        caption = captions.get(key)
        if caption is None:
            print("  ! %s — %s için başlık tanımlı değil, atlandı" % (name, key))
            continue

        src = Image.open(os.path.join(src_dir, name))
        if min(src.size) < 1000:
            print("  ! %s — çözünürlük düşük (%dx%d). Ham ekran görüntüsü "
                  "kullanın; WhatsApp gibi araçlar görseli küçültür."
                  % (name, src.width, src.height))

        stem = os.path.splitext(name)[0] + ".png"
        for tw, th, magaza in TARGETS:
            kok = ANDROID_OUT if magaza == "android" else IOS_OUT
            out_dir = os.path.join(kok, set_adi, "%dx%d" % (tw, th))
            os.makedirs(out_dir, exist_ok=True)
            img = compose(os.path.join(src_dir, name), caption, (tw, th),
                          key=key, redactions=redactions)
            kaydet(img, os.path.join(out_dir, stem))
            made += 1
        print("  + %s" % name)

    print("\n%d dosya uretildi (set: %s)" % (made, set_adi))
    print("  android -> %s" % os.path.join(ANDROID_OUT, set_adi))
    print("  ios     -> %s" % os.path.join(IOS_OUT, set_adi))
    if set_adi == "set_d":
        topla_final()


if __name__ == "__main__":
    main()
