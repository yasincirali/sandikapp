"""App Store Connect'te yeni sürüm sayfasını hazırlar. İncelemeye GÖNDERMEZ.

Neden (yasin 2026-12-27, "asc review sayfası oluştur ve orayı latest buildi
seçerek doldur doğru verilerle"): `surum_cikar` lane'i yalnız sürüm notunu
yazar ve build'i ancak gönderirken bağlar. Burada sürüm açılır, build
seçilir, Yenilikler yazılır; öteki alanlar yayındaki sürümden taşınır.

Kurallar:
  * İncelemede ya da yayın bekleyen sürüm varsa DURUR.
  * Aynı numarada düzenlenebilir sürüm varsa onu kullanır; orada dolu olan
    alana (Yenilikler dışında) dokunmaz.
  * Yaş beyanı, gizlilik, demo şifresi gibi beyan/sır alanlarına dokunmaz.
  * Varsayılan KURU koşu; yazmak için `--uygula`. Gönderim kodu yoktur.

    python tool/asc_surum_hazirla.py 1.1.12 1785274770 [--uygula]
"""
import argparse
import importlib.util
import os
import sys

_yol = os.path.join(os.path.dirname(os.path.abspath(__file__)), "asc_in_app_events.py")
_spec = importlib.util.spec_from_file_location("asc_in_app_events", _yol)
aie = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(aie)

DUZENLENEBILIR = {"PREPARE_FOR_SUBMISSION", "DEVELOPER_REJECTED", "REJECTED", "METADATA_REJECTED"}
YAYINDA = {"READY_FOR_SALE", "REPLACED_WITH_NEW_VERSION", "REMOVED_FROM_SALE", "DEVELOPER_REMOVED_FROM_SALE"}
TASINAN = ("description", "keywords", "promotionalText", "supportUrl", "marketingUrl")
NOT_DOSYASI = {"tr": "tr", "en-US": "en"}


def anahtar(s):
    return tuple(int(x) for x in s.split("."))


def surum_sec(surumler, no):
    """(yayındaki, düzenlenecek | None, engel | None) — saf."""
    engel = [v["attributes"]["versionString"] + " " + v["attributes"]["appStoreState"] for v in surumler
             if v["attributes"]["appStoreState"] not in DUZENLENEBILIR | YAYINDA]
    acik = [v for v in surumler if v["attributes"]["appStoreState"] in DUZENLENEBILIR]
    baska = [v["attributes"]["versionString"] for v in acik if v["attributes"]["versionString"] != no]
    yayin = [v for v in surumler if v["attributes"]["appStoreState"] in YAYINDA]
    canli = max(yayin, key=lambda v: anahtar(v["attributes"]["versionString"]))
    if engel:
        return canli, None, "incelemede/bekleyen sürüm var: " + ", ".join(engel)
    if baska:
        return canli, None, "başka numarada açık sürüm var: " + ", ".join(baska)
    if anahtar(no) <= anahtar(canli["attributes"]["versionString"]):
        return canli, None, f"{no} yayındaki sürümden yeni değil"
    return canli, (acik[0] if acik else None), None


def eksik_alanlar(canli, yeni):
    """Yayındaki dolu, yeni sürümde boş olan alanlar — saf."""
    return {k: canli[k] for k in TASINAN if canli.get(k) and not yeni.get(k)}


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("surum")
    ap.add_argument("build")
    ap.add_argument("--uygula", action="store_true")
    a = ap.parse_args()

    notlar = {}
    for dil, klasor in NOT_DOSYASI.items():
        with open(os.path.join(aie.KOK, "store_listing", "ios", klasor, "whats_new.txt"), encoding="utf-8") as f:
            notlar[dil] = f.read().strip()
        if not notlar[dil] or len(notlar[dil]) > 4000:
            sys.exit(f"{dil}: sürüm notu boş ya da 4000 karakteri aşıyor")

    asc = aie.Asc()
    app_id = asc.get("/apps", **{"filter[bundleId]": aie.BUNDLE_ID})["data"][0]["id"]
    surumler = asc.get(f"/apps/{app_id}/appStoreVersions", limit=50, **{"filter[platform]": "IOS"})["data"]
    canli, hedef, engel = surum_sec(surumler, a.surum)
    if engel:
        sys.exit("DUR: " + engel)
    print(f"Yayında: {canli['attributes']['versionString']}")

    bl = asc.get("/builds", **{"filter[app]": app_id, "filter[version]": a.build,
                               "filter[preReleaseVersion.version]": a.surum})["data"]
    if len(bl) != 1:
        sys.exit(f"DUR: {a.surum} ({a.build}) derlemesi bulunamadı")
    b = bl[0]["attributes"]
    if b["processingState"] != "VALID" or b["expired"] or b.get("buildAudienceType") != "APP_STORE_ELIGIBLE":
        sys.exit(f"DUR: derleme App Store'a uygun değil: {b['processingState']}")
    print(f"Derleme: {a.build} geçerli")

    if not a.uygula:
        print(("Var olan sürüm kullanılacak" if hedef else "Yeni sürüm açılacak") + ". Kuru koşu, yazılmadı.")
        return

    if hedef is None:
        c = canli["attributes"]
        hedef = asc.post("/appStoreVersions", {
            "type": "appStoreVersions",
            # Yayın seçeneği ve telif, yayındaki sürümünkiyle aynı.
            "attributes": {"platform": "IOS", "versionString": a.surum,
                           "copyright": c["copyright"], "releaseType": c["releaseType"]},
            "relationships": {"app": {"data": {"type": "apps", "id": app_id}},
                              "build": {"data": {"type": "builds", "id": bl[0]["id"]}}},
        })["data"]
        print(f"+ {a.surum} açıldı")
    else:
        asc.patch(f"/appStoreVersions/{hedef['id']}/relationships/build",
                  {"type": "builds", "id": bl[0]["id"]})
        print("= var olan sürüme derleme seçildi")

    def diller(vid):
        return {x["attributes"]["locale"]: x for x in
                asc.get(f"/appStoreVersions/{vid}/appStoreVersionLocalizations")["data"]}

    eski, yeni = diller(canli["id"]), diller(hedef["id"])
    for dil, e in eski.items():
        if dil not in notlar:
            sys.exit(f"DUR: {dil} için sürüm notu yok")
        if dil in yeni:
            veri = eksik_alanlar(e["attributes"], yeni[dil]["attributes"])
            veri["whatsNew"] = notlar[dil]
            asc.patch(f"/appStoreVersionLocalizations/{yeni[dil]['id']}", {
                "type": "appStoreVersionLocalizations", "id": yeni[dil]["id"], "attributes": veri})
        else:
            veri = {k: e["attributes"][k] for k in TASINAN if e["attributes"].get(k)}
            veri.update(locale=dil, whatsNew=notlar[dil])
            asc.post("/appStoreVersionLocalizations", {
                "type": "appStoreVersionLocalizations", "attributes": veri,
                "relationships": {"appStoreVersion": {"data": {"type": "appStoreVersions", "id": hedef["id"]}}}})
        print(f"✓ {dil}: yazılan alanlar {sorted(k for k in veri if k != 'locale')}")
    print("Hazır. İncelemeye gönderilmedi.")


if __name__ == "__main__":
    main()
