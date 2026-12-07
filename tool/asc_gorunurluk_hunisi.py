#!/usr/bin/env python3
"""App Store görünürlük hunisi: gösterim → ürün sayfası → indirme (son 7 gün).

Neden (görünürlük turu, yasin "hepsini yap" 2026-12-07): satış raporu yalnız
indirme sayıyor; mağazada kaç kişinin bizi GÖRDÜĞÜ ve sayfaya girdiği
bilinmiyordu. Hangi adımın görünürlükte, hangisinin dönüşümde kaybettiği bu
iki sayı olmadan okunamaz. Kaynak: App Store Connect Analytics Reports API.

Akış: uygulama için bir kez ONGOING rapor isteği açılır (tek yazma işlemi,
geri alınabilir; Apple ilk veriyi 1-2 gün sonra üretir), sonra her koşuda
yalnız okunur: "App Store Discovery and Engagement" (gösterim, sayfa
görüntüleme) ve "App Downloads" (indirme, kaynak türü, kampanya) günlük
örnekleri. Paylaşım bağlantılarımız `ct=` kampanyası taşıdığı için
(Magaza.indirBaglantisi) kampanya kırılımı paylaşımın getirdiği indirmeyi gösterir.

Repo herkese açık → logda yalnız ADET. Anahtar: önce ASC_SATIS_*, yoksa ASC_*.
Analytics rapor isteği için anahtar rolü yetmezse 403 basılır ve iş yeşil biter;
o durumda yasin Admin rollü anahtar açar (YAPMAN_GEREKENLER).
"""
import csv
import datetime as dt
import gzip
import io
import os
import time
from collections import Counter

API = "https://api.appstoreconnect.apple.com/v1"
APP_ID = "6786837699"
RAPORLAR = ("App Store Discovery and Engagement", "App Downloads")


def anahtar():
    for on in ("ASC_SATIS_", "ASC_"):
        kid, iss, key = (os.environ.get(on + s) for s in ("KEY_ID", "ISSUER_ID", "KEY_CONTENT"))
        if kid and iss and key:
            return on, kid, iss, key
    return None


def token(kid, iss, key):
    import jwt
    simdi = int(time.time())
    return jwt.encode({"iss": iss, "iat": simdi, "exp": simdi + 900, "aud": "appstoreconnect-v1"},
                      key, algorithm="ES256", headers={"kid": kid, "typ": "JWT"})


def topla(satirlar):
    """TSV satırlarından huni sayıları. Sütun adları Apple'ın raporundaki gibi;
    eksik sütun sessizce sıfır sayılır (Apple sütun eklerse kırılmasın)."""
    olay, kaynak, kampanya, indirme = Counter(), Counter(), Counter(), 0
    for s in satirlar:
        n = int(float(s.get("Counts") or 0))
        if "Event" in s:  # Discovery and Engagement
            olay[s["Event"]] += n
        elif "Download Type" in s:  # App Downloads
            if s["Download Type"].lower().startswith(("first", "redownload")):
                indirme += n
                kaynak[s.get("Source Type") or "?"] += n
                if s.get("Campaign"):
                    kampanya[s["Campaign"]] += n
    return olay, indirme, kaynak, kampanya


def main():
    a = anahtar()
    if not a:
        print("atlandı: ASC anahtarı yok")
        return 0
    import requests
    on, kid, iss, key = a
    h = {"Authorization": f"Bearer {token(kid, iss, key)}"}

    def get(yol, **p):
        r = requests.get(yol if yol.startswith("http") else API + yol, headers=h, params=p, timeout=60)
        r.raise_for_status()
        return r.json()

    r = requests.get(f"{API}/apps/{APP_ID}/analyticsReportRequests", headers=h,
                     params={"filter[accessType]": "ONGOING"}, timeout=60)
    if r.status_code in (401, 403):
        print(f"HUNI|yetki|{on}* anahtarı Analytics raporunu göremiyor ({r.status_code}); Admin rollü anahtar gerekli")
        return 0
    r.raise_for_status()
    istekler = r.json()["data"]
    if not istekler:
        body = {"data": {"type": "analyticsReportRequests", "attributes": {"accessType": "ONGOING"},
                         "relationships": {"app": {"data": {"type": "apps", "id": APP_ID}}}}}
        c = requests.post(f"{API}/analyticsReportRequests", headers=h, json=body, timeout=60)
        if c.status_code in (401, 403):
            print(f"HUNI|yetki|rapor isteği açılamadı ({c.status_code}); Admin rollü anahtar gerekli")
            return 0
        c.raise_for_status()
        print("HUNI|kuruldu|rapor isteği açıldı; Apple ilk veriyi 1-2 gün içinde üretir")
        return 0

    sinir = (dt.date.today() - dt.timedelta(days=8)).isoformat()
    satirlar = []
    for ad in RAPORLAR:
        raporlar = get(f"/analyticsReportRequests/{istekler[0]['id']}/reports", **{"filter[name]": ad})["data"]
        for rap in raporlar:
            ornekler = get(f"/analyticsReports/{rap['id']}/instances", **{"filter[granularity]": "DAILY"})["data"]
            for o in ornekler:
                if (o["attributes"].get("processingDate") or "") < sinir:
                    continue
                for seg in get(f"/analyticsReportInstances/{o['id']}/segments")["data"]:
                    ham = requests.get(seg["attributes"]["url"], timeout=120).content
                    metin = gzip.decompress(ham).decode("utf-8")
                    satirlar += list(csv.DictReader(io.StringIO(metin), delimiter="\t"))

    olay, indirme, kaynak, kampanya = topla(satirlar)
    gosterim = olay.get("Impression", 0)
    sayfa = olay.get("Page view", 0)
    print(f"HUNI|7gun|gösterim={gosterim} sayfa={sayfa} indirme={indirme}")
    if gosterim:
        print(f"HUNI|oran|sayfa/gösterim=%{100 * sayfa / gosterim:.1f}"
              + (f" indirme/sayfa=%{100 * indirme / sayfa:.1f}" if sayfa else ""))
    for k, n in kaynak.most_common(6):
        print(f"HUNI|kaynak|{k}={n}")
    for k, n in kampanya.most_common(8):
        print(f"HUNI|kampanya|{k}={n}")
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
