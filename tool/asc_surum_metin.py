"""Hazırlanan sürüme mağaza metinlerini girer. İncelemeye GÖNDERMEZ.

Kaynak store_listing/ios: tr ve en açıklama, en-US anahtar kelime + alt
başlık, en-GB yeni dil (anahtar kelime + alt başlık; gerisi en-US ile aynı).
Türkçe anahtar kelime, alt başlık, adlar ve tanıtım metni DEĞİŞMEZ.
Yalnız PREPARE_FOR_SUBMISSION sürümde yazar; varsayılan kuru koşu.

    python tool/asc_surum_metin.py 1.1.12 [--uygula]
"""
import argparse
import importlib.util
import os
import sys

_yol = os.path.join(os.path.dirname(os.path.abspath(__file__)), "asc_in_app_events.py")
_spec = importlib.util.spec_from_file_location("asc_in_app_events", _yol)
aie = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(aie)

SINIR = {"description": 4000, "keywords": 100, "subtitle": 30}


def kaynak(*yol):
    with open(os.path.join(aie.KOK, "store_listing", "ios", *yol), encoding="utf-8") as f:
        return f.read().strip()


def metinler():
    """{dil: {surum: {...}, bilgi: {...}}}; sınırı aşan alan durdurur."""
    m = {
        "tr": {"surum": {"description": kaynak("tr", "description.txt")}, "bilgi": {}},
        "en-US": {"surum": {"description": kaynak("en", "description.txt"),
                            "keywords": kaynak("en", "keywords.txt")},
                  "bilgi": {"subtitle": kaynak("en", "subtitle.txt")}},
        "en-GB": {"surum": {"description": kaynak("en", "description.txt"),
                            "keywords": kaynak("en-GB", "keywords.txt")},
                  "bilgi": {"subtitle": kaynak("en-GB", "subtitle.txt")}},
    }
    for dil, b in m.items():
        for k, v in {**b["surum"], **b["bilgi"]}.items():
            if not v or len(v) > SINIR[k]:
                sys.exit(f"{dil} {k}: boş ya da sınırı aşıyor ({len(v)})")
    return m


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("surum")
    ap.add_argument("--uygula", action="store_true")
    a = ap.parse_args()
    m = metinler()
    asc = aie.Asc()
    app_id = asc.get("/apps", **{"filter[bundleId]": aie.BUNDLE_ID})["data"][0]["id"]
    v = [x for x in asc.get(f"/apps/{app_id}/appStoreVersions", limit=50, **{"filter[platform]": "IOS"})["data"]
         if x["attributes"]["versionString"] == a.surum and
         x["attributes"]["appStoreState"] == "PREPARE_FOR_SUBMISSION"]
    i = [x for x in asc.get(f"/apps/{app_id}/appInfos")["data"]
         if x["attributes"]["appStoreState"] == "PREPARE_FOR_SUBMISSION"]
    if len(v) != 1 or len(i) != 1:
        sys.exit("DUR: hazırlanan sürüm ya da uygulama bilgisi bulunamadı")
    vid, iid = v[0]["id"], i[0]["id"]

    def lok(yol):
        return {x["attributes"]["locale"]: x for x in asc.get(yol)["data"]}

    def yaz(tur, ust, ust_id, var, dil, veri, yeni_ek):
        """Dil varsa farkı yazar, yoksa dili ekler."""
        if dil in var:
            fark = {k: x for k, x in veri.items() if var[dil]["attributes"].get(k) != x}
            print(f"{dil} {tur}: {'değişecek ' + str(sorted(fark)) if fark else 'aynı'}")
            if fark and a.uygula:
                asc.patch(f"/{tur}/{var[dil]['id']}", {"type": tur, "id": var[dil]["id"], "attributes": fark})
        else:
            print(f"{dil} {tur}: eklenecek {sorted({**yeni_ek, **veri})}")
            if a.uygula:
                asc.post(f"/{tur}", {"type": tur, "attributes": {"locale": dil, **yeni_ek, **veri},
                                     "relationships": {ust: {"data": {"type": ust + "s", "id": ust_id}}}})

    bilgi_yol, surum_yol = f"/appInfos/{iid}/appInfoLocalizations", f"/appStoreVersions/{vid}/appStoreVersionLocalizations"
    bilgi, surum = lok(bilgi_yol), lok(surum_yol)
    us_b, us_s = bilgi["en-US"]["attributes"], surum["en-US"]["attributes"]
    for dil, b in m.items():
        if b["bilgi"]:
            yaz("appInfoLocalizations", "appInfo", iid, bilgi, dil, b["bilgi"],
                {k: us_b[k] for k in ("name", "privacyPolicyUrl")})
    if a.uygula:
        surum = lok(surum_yol)  # ASC yeni dili sürüme kendiliğinden eklemiş olabilir
    ek = {k: us_s[k] for k in ("whatsNew", "promotionalText", "supportUrl", "marketingUrl")}
    for dil, b in m.items():
        yaz("appStoreVersionLocalizations", "appStoreVersion", vid, surum, dil,
            {**(ek if dil == "en-GB" else {}), **b["surum"]}, {})

    if not a.uygula:
        print("Kuru koşu, yazılmadı.")
        return
    bilgi, surum = lok(bilgi_yol), lok(surum_yol)
    for dil, b in m.items():
        kotu = [k for k, x in b["bilgi"].items() if bilgi[dil]["attributes"].get(k) != x]
        kotu += [k for k, x in b["surum"].items() if surum[dil]["attributes"].get(k) != x]
        if kotu:
            sys.exit(f"DUR: {dil} geri okumada farklı: {kotu}")
        print(f"✓ {dil}: geri okuma aynı")
    print("Metinler girildi. İncelemeye gönderilmedi.")


if __name__ == "__main__":
    main()
