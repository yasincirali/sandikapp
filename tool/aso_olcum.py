"""ASO ölçümü — App Store + Google Play TR, salt okunur, tek JSON.

Neden ayrı betik ve CI'da: bulut oturumunun ağ politikası Apple ve Google
mağaza uçlarını kapatıyor; `aso_siralama.py` yalnız yasin'in makinesinde
koşuyordu ve ölçüm defteri 20 Eylül'den beri boş kaldı. Bu betik GitHub
Actions'ta (`aso-olcum.yml`) haftalık koşar, sonucu artifact olarak bırakır.

Ölçtükleri:
  1. App Store TR arama sırası (iTunes Search API) + her sorgunun ilk 10'u
  2. Google Play TR arama sırası (google-play-scraper) + ilk 10
  3. Kendi kayıtlarımız: puan, yorum, diller, sürüm (iTunes lookup, Play)
  4. ASC'de CANLI ve hazırlanan metadata: ad, alt başlık, anahtar kelime,
     tanıtım metni — YALNIZ GET (ASC_* secret'ları varsa). Hiçbir şey yazmaz.

    pip install requests pyjwt cryptography google-play-scraper
    python tool/aso_olcum.py > aso.json
"""
import json
import os
import sys
import time
import urllib.parse
from datetime import date

import requests

APP_ID = 6786837699
BUNDLE_ID = "com.sandik.app"
PLAY_ID = "com.sandik.app"
ULKE = "tr"

# Eylül planının sorguları + marka varyantları + kategori kelimeleri.
# Marka sorguları bilinçli olarak çok: "adı yazıldığında üstte çıkmak"
# (yasin 2026-10-17) doğrudan bunlarla ölçülür.
SORGULAR = [
    "sandık", "sandik", "Sandık", "sandık portföy", "sandık uygulama",
    "sandık portföy takibi", "sandik portfoy",
    "portföy takibi", "portföy takip", "portföy", "portfoy",
    "hisse takip", "hisse senedi takip", "borsa takip", "bist",
    "fon takip", "tefas", "yatırım takip", "varlık takip",
    "altın takip", "döviz takip", "temettü takip", "temettü",
    "enflasyon", "reel getiri", "kâr zarar", "birikim",
    "kripto takip", "net değer",
    # Yalnız en-US anahtar alanında olan kelimeler: Türkiye vitrini en-US
    # yerelleştirmesini indeksliyor mu, bunlarla ölçülür.
    "cpi", "wealth", "dividend tracker", "turkish stocks",
    # 2026-11-10: şapkasız yazımlar (en-US alanı) ve düşük rekabetli uzun
    # kuyruk adayları. "altın", "döviz", "hisse" gibi baş kelimelerde ilk
    # 200'de yokuz; kazanılabilir olan bunlar, etkisi buradan izlenir.
    "portfoy takip", "altin takip", "halka arz", "halka arz takip",
    "gümüş", "mevduat takip", "bes takip",
    # 2026-12-10 (görünürlük turu): en-GB anahtar alanına giren kelimeler ve
    # en-US için önerilen dividend/gold. Alan girilmeden önce taban ölçülsün
    # ki "geldi mi" sorusu tek bakışta yanıtlansın.
    "zekat", "bilezik", "faiz hesaplama", "emeklilik", "maliyet hesaplama",
    "enflasyon hesaplama", "dividend", "gold",
    # 2026-12-11: Apple Ads "Sandık TR Kategori" kampanyasındaki ve organikte
    # ölçülmeyen kelimeler; reklam organik sırayı da kaldırıyor mu (halo),
    # kampanya süresince ve sonrasında bununla görülür.
    "temettü takvimi", "gram altın takip", "bist takip",
]

# Marka sorguları: "yeni giren rakip" taramasına girmez (marka sonuçlarında
# ilgisiz uygulamalar dönüp duruyor, rakip değiller).
MARKA = {"sandık", "sandik", "Sandık", "sandık portföy", "sandık uygulama",
         "sandık portföy takibi", "sandik portfoy"}


def _sira_listesi(bolum, sorgular_anahtari=None):
    """{sorgu: sira} — app_store bölümü düz, play bölümü 'sorgular' altında."""
    d = (bolum or {}).get(sorgular_anahtari, {}) if sorgular_anahtari else (bolum or {})
    return {q: (v or {}).get("sira") for q, v in d.items() if isinstance(v, dict)}


def ortanca(degerler):
    """Saf: None'ları atıp ortanca; hiç sayı yoksa None. Çift sayıda
    elemanda alt-orta (sıra tam sayı kalsın)."""
    s = sorted(x for x in degerler if isinstance(x, int))
    if not s:
        return None
    return s[(len(s) - 1) // 2]


def ortanca_tablosu(simdi, oncekiler):
    """Saf: {sorgu: {"simdi", "ortanca", "aralik"}}.

    Neden (görünürlük turu 2026-12-10): alanlar değişmeden iki günde
    fon takip 29→45, altin takip 36→56 oynadı. 20 üstü sıralarda tek koşu
    gürültü; karar bu koşu + önceki iki koşunun ortancasıyla verilir.
    """
    out = {}
    for q, s in simdi.items():
        hepsi = [s] + [o.get(q) for o in oncekiler]
        sayilar = [x for x in hepsi if isinstance(x, int)]
        out[q] = {"simdi": s, "ortanca": ortanca(hepsi),
                  "aralik": [min(sayilar), max(sayilar)] if sayilar else None}
    return out


def yeni_girenler(simdi_ilk10, onceki_ilk10):
    """Saf: marka dışı sorgularda bu koşunun ilk 10'unda olup önceki
    koşunun ilk 10'unda olmayanlar. {sorgu: [{"ad", "id", ...}]}."""
    out = {}
    for q, v in simdi_ilk10.items():
        if q in MARKA or q not in onceki_ilk10:
            continue
        eski = {x.get("id") for x in onceki_ilk10[q]}
        yeni = [x for x in v if x.get("id") not in eski]
        if yeni:
            out[q] = yeni
    return out


def _ilk10(bolum):
    return {q: v.get("ilk10") or [] for q, v in (bolum or {}).items()
            if isinstance(v, dict) and "ilk10" in v}


def onceki_olcumler(klasor="onceki"):
    """Önceki koşuların aso.txt'leri (iş akışı indirir), yeniden eskiye.
    Her biri {"app_store": {...}, "play": {...}}. Klasör yoksa boş liste."""
    import glob
    import os
    sonuc = []
    for yol in sorted(glob.glob(os.path.join(klasor, "*", "aso.txt")), reverse=True):
        d = {}
        try:
            for satir in open(yol, encoding="utf-8"):
                for k in ("app_store", "play"):
                    on = f"ASO|{k}|"
                    i = satir.find(on)
                    if i >= 0:
                        d[k] = json.loads(satir[i + len(on):])
        except (OSError, ValueError):
            continue
        if d:
            sonuc.append(d)
    return sonuc


def itunes_ara(term, limit=200):
    q = urllib.parse.urlencode(
        {"term": term, "country": ULKE, "entity": "software", "limit": limit})
    r = requests.get("https://itunes.apple.com/search?" + q, timeout=30)
    r.raise_for_status()
    return r.json()["results"]


def ozet(x):
    return {
        "ad": x.get("trackName"), "id": x.get("trackId"),
        "puan": round(x.get("averageUserRating") or 0, 2),
        "yorum": x.get("userRatingCount") or 0,
        "satici": x.get("sellerName"),
        "cikis": (x.get("releaseDate") or "")[:10],
        "guncel": (x.get("currentVersionReleaseDate") or "")[:10],
    }


def app_store():
    out = {}
    for t in SORGULAR:
        try:
            res = itunes_ara(t)
            ids = [x["trackId"] for x in res]
            out[t] = {
                "toplam": len(res),
                "sira": ids.index(APP_ID) + 1 if APP_ID in ids else None,
                "ilk10": [ozet(x) for x in res[:10]],
            }
        except Exception as e:  # tek sorgu ölçümü kesmesin
            out[t] = {"hata": type(e).__name__}
        time.sleep(1.5)  # API ~20 istek/dk sınırı
    return out


def kendi_app_store():
    r = requests.get("https://itunes.apple.com/lookup",
                     params={"id": APP_ID, "country": ULKE}, timeout=30)
    d = r.json().get("results") or []
    if not d:
        return None
    a = d[0]
    return {**ozet(a), "surum": a.get("version"),
            "diller": a.get("languageCodesISO2A"),
            "tur": a.get("primaryGenreName"), "turler": a.get("genres"),
            "boyut_mb": round(int(a.get("fileSizeBytes") or 0) / 1e6, 1),
            "aciklama_bas": (a.get("description") or "")[:400],
            "surum_notu": (a.get("releaseNotes") or "")[:300],
            "ekran_sayisi": len(a.get("screenshotUrls") or []),
            "ipad": len(a.get("ipadScreenshotUrls") or [])}


def play():
    try:
        from google_play_scraper import app as papp, search
    except ImportError:
        return {"hata": "google-play-scraper yok"}
    out = {"sorgular": {}}
    try:
        a = papp(PLAY_ID, lang="tr", country="tr")
        out["kendi"] = {k: a.get(k) for k in (
            "title", "summary", "score", "ratings", "reviews", "installs",
            "realInstalls", "version", "updated", "genre", "contentRating")}
    except Exception as e:
        out["kendi"] = {"hata": type(e).__name__}
    for t in SORGULAR:
        try:
            res = search(t, lang="tr", country="tr", n_hits=30)
            ids = [x.get("appId") for x in res]
            out["sorgular"][t] = {
                "toplam": len(res),
                "sira": ids.index(PLAY_ID) + 1 if PLAY_ID in ids else None,
                "ilk10": [{"ad": x.get("title"), "id": x.get("appId"),
                           "puan": x.get("score"), "kurulum": x.get("installs")}
                          for x in res[:10]],
            }
        except Exception as e:
            out["sorgular"][t] = {"hata": type(e).__name__}
        time.sleep(1)
    return out


def asc_metadata():
    """ASC'den salt okunur metadata. Secret yoksa sessizce atlanır."""
    if not os.environ.get("ASC_KEY_CONTENT"):
        return {"atlandi": "ASC_* secret yok"}
    import jwt
    simdi = int(time.time())
    tok = jwt.encode(
        {"iss": os.environ["ASC_ISSUER_ID"], "iat": simdi, "exp": simdi + 900,
         "aud": "appstoreconnect-v1"},
        os.environ["ASC_KEY_CONTENT"], algorithm="ES256",
        headers={"kid": os.environ["ASC_KEY_ID"], "typ": "JWT"})
    s = requests.Session()
    s.headers["Authorization"] = f"Bearer {tok}"
    api = "https://api.appstoreconnect.apple.com/v1"

    def get(yol, **p):
        r = s.get(api + yol, params=p, timeout=30)
        if r.status_code >= 400:
            return {"hata": r.status_code}
        return r.json()

    app = get("/apps", **{"filter[bundleId]": BUNDLE_ID})
    if "hata" in app or not app.get("data"):
        return {"hata": "uygulama bulunamadı"}
    aid = app["data"][0]["id"]
    out = {"primaryLocale": app["data"][0]["attributes"].get("primaryLocale"),
           "appInfos": [], "surumler": []}
    infos = get(f"/apps/{aid}/appInfos")
    for inf in infos.get("data", []):
        locs = get(f"/appInfos/{inf['id']}/appInfoLocalizations")
        out["appInfos"].append({
            "durum": inf["attributes"].get("appStoreState") or inf["attributes"].get("state"),
            "yerel": [{"dil": l["attributes"].get("locale"),
                       "ad": l["attributes"].get("name"),
                       "altbaslik": l["attributes"].get("subtitle")}
                      for l in locs.get("data", [])]})
    vers = get(f"/apps/{aid}/appStoreVersions", limit=4,
               **{"filter[platform]": "IOS"})
    for v in vers.get("data", []):
        locs = get(f"/appStoreVersions/{v['id']}/appStoreVersionLocalizations")
        out["surumler"].append({
            "surum": v["attributes"].get("versionString"),
            "durum": v["attributes"].get("appStoreState"),
            "yerel": [{"dil": l["attributes"].get("locale"),
                       "anahtar": l["attributes"].get("keywords"),
                       "tanitim": l["attributes"].get("promotionalText"),
                       "aciklama_bas": (l["attributes"].get("description") or "")[:200]}
                      for l in locs.get("data", [])]})
    return out


def main():
    sonuc = {"tarih": date.today().isoformat(),
             "app_store_kendi": kendi_app_store(),
             "asc": asc_metadata(),
             "app_store": app_store(),
             "play": play()}
    # Bölüm başına TEK satır: Actions logu satır başına zaman damgası ekler
    # ve uzun çıktının başını kırpabilir; satır satır okunur kalsın.
    for k, v in sonuc.items():
        print(f"ASO|{k}|" + json.dumps(v, ensure_ascii=False), flush=True)
    # Önceki iki koşu (iş akışı `onceki/` altına indirir; yoksa boş).
    oncekiler = onceki_olcumler()[:2]
    as_ort = ortanca_tablosu(_sira_listesi(sonuc["app_store"]),
                             [_sira_listesi(o.get("app_store")) for o in oncekiler])
    pl_ort = ortanca_tablosu(_sira_listesi(sonuc["play"], "sorgular"),
                             [_sira_listesi(o.get("play"), "sorgular") for o in oncekiler])
    yeni = {}
    if oncekiler:
        yeni = {"app_store": yeni_girenler(_ilk10(sonuc["app_store"]),
                                           _ilk10(oncekiler[0].get("app_store"))),
                "play": yeni_girenler(_ilk10((sonuc["play"] or {}).get("sorgular")),
                                      _ilk10((oncekiler[0].get("play") or {}).get("sorgular")))}
    print("ASO|ozet|" + json.dumps({"onceki_kosu": len(oncekiler),
                                    "app_store_ortanca": as_ort, "play_ortanca": pl_ort,
                                    "yeni_giren": yeni}, ensure_ascii=False), flush=True)
    # Kısa tablo stderr'e: Actions logunda okunur.
    print(f"\nsorgu | App Store sıra (ortanca, {len(oncekiler) + 1} koşu) | Play sıra (ortanca)",
          file=sys.stderr)
    for t in SORGULAR:
        a, p = as_ort.get(t, {}), pl_ort.get(t, {})
        print(f"{t} | {a.get('simdi')} ({a.get('ortanca')}) | {p.get('simdi')} ({p.get('ortanca')})",
              file=sys.stderr)
    for magaza, d in yeni.items():
        for q, liste in d.items():
            adlar = ", ".join(f"{x.get('ad')} ({x.get('guncel') or x.get('kurulum') or '-'})"
                              for x in liste)
            print(f"yeni giren [{magaza}] {q}: {adlar}", file=sys.stderr)


if __name__ == "__main__":
    main()
