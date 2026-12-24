"""Yayındaki iOS sürümünün Türkçe tanıtım metnini (Promotional Text) yazar.

Kullanıcı isteği 2026-12-24 ("Yaz"): Aralık tanıtım metni. Tanıtım metni
incelemesiz ve sürümsüz değişir. Yalnız en yeni READY_FOR_SALE sürümün `tr`
yerelleştirmesine yazılır; önceki metin loga basılır (geri koymak için).

    python tool/asc_tanitim_yaz.py "METİN"            # kuru
    python tool/asc_tanitim_yaz.py --uygula "METİN"   # yazar
"""
import argparse
import importlib.util
import os
import sys

_yol = os.path.join(os.path.dirname(os.path.abspath(__file__)), "asc_in_app_events.py")
_spec = importlib.util.spec_from_file_location("asc_in_app_events", _yol)
aie = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(aie)

SINIR = 170


def surum_anahtari(s):
    try:
        return tuple(int(x) for x in s.split("."))
    except ValueError:
        return (-1,)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("metin")
    ap.add_argument("--uygula", action="store_true")
    a = ap.parse_args()
    metin = a.metin.strip()
    if not metin or len(metin) > SINIR:
        sys.exit(f"Metin boş ya da {SINIR} karakteri aşıyor ({len(metin)}).")
    asc = aie.Asc()
    app = asc.get("/apps", **{"filter[bundleId]": aie.BUNDLE_ID})["data"]
    if not app:
        sys.exit("Uygulama bulunamadı.")
    surumler = [v for v in asc.get(f"/apps/{app[0]['id']}/appStoreVersions", limit=10,
                                   **{"filter[platform]": "IOS"})["data"]
                if v["attributes"].get("appStoreState") == "READY_FOR_SALE"]
    if not surumler:
        sys.exit("Yayında sürüm yok.")
    v = max(surumler, key=lambda x: surum_anahtari(x["attributes"].get("versionString", "")))
    ad = v["attributes"].get("versionString")
    lok = [l for l in asc.get(f"/appStoreVersions/{v['id']}/appStoreVersionLocalizations")["data"]
           if l["attributes"].get("locale") == "tr"]
    if not lok:
        sys.exit(f"{ad}: tr yerelleştirmesi yok.")
    lok = lok[0]
    print(f"{ad} önceki metin: {lok['attributes'].get('promotionalText')}")
    print(f"{ad} yeni metin ({len(metin)}/{SINIR}): {metin}")
    if lok["attributes"].get("promotionalText") == metin:
        print("Zaten aynı, değişiklik yok.")
        return
    if not a.uygula:
        print("Kuru koşu, yazılmadı.")
        return
    asc.patch(f"/appStoreVersionLocalizations/{lok['id']}", {
        "type": "appStoreVersionLocalizations", "id": lok["id"],
        "attributes": {"promotionalText": metin}})
    son = asc.get(f"/appStoreVersionLocalizations/{lok['id']}")["data"]["attributes"].get("promotionalText")
    print(f"✓ {ad}: yazıldı, okunan: {son}")


if __name__ == "__main__":
    main()
