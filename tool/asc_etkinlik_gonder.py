"""Kurulmuş In-App Event taslaklarını App Store incelemesine gönderir.

Kullanıcı kararı 2026-12-19 ("reviewe gönderebilirsin"): Ocak etkinliklerini
incelemeye göndermeyi Claude'a bıraktı. 2026-09-30 kuralı ("gönderimi ben
yapayım") bu yüzden yalnız açık istekle esner: gönderim hâlâ elle tetiklenir,
varsayılan KURU koşu yalnız durumu yazar.

Güvenlik kuralları:
  * Yalnız adı verilen referanslar gönderilir; başka hiçbir şey eklenmez.
  * Uygulamada açık (gönderilmemiş ya da incelemedeki) bir inceleme gönderimi
    varsa ve içinde etkinlik DIŞI bir öğe (sürüm, ürün sayfası, deney) varsa
    koşu DURUR: o gönderime etkinlik eklemek sürümü de incelemeye yollar.
  * Etkinlik DRAFT / READY_FOR_REVIEW / REJECTED / DEVELOPER_REJECTED dışında
    bir durumdaysa (zaten incelemede, onaylı, yayında) dokunulmaz.
  * Her dilin iki görseli de COMPLETE değilse koşu durur.

    python tool/asc_etkinlik_gonder.py enflasyon-gunu-2027-01 hedef-2027-01          # kuru
    python tool/asc_etkinlik_gonder.py --gonder enflasyon-gunu-2027-01 hedef-2027-01 # gönder
"""
import argparse
import importlib.util
import os
import sys

_yol = os.path.join(os.path.dirname(os.path.abspath(__file__)), "asc_in_app_events.py")
_spec = importlib.util.spec_from_file_location("asc_in_app_events", _yol)
aie = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(aie)

GONDERILEBILIR = {"DRAFT", "READY_FOR_REVIEW", "REJECTED", "DEVELOPER_REJECTED"}
ACIK_GONDERIM = "READY_FOR_REVIEW,WAITING_FOR_REVIEW,IN_REVIEW,UNRESOLVED_ISSUES"
GORSEL_TAMAM = {"COMPLETE", "UPLOAD_COMPLETE"}


def engel_ogeler(ogeler):
    """Etkinlik dışı inceleme öğelerinin kimliklerini döndürür (saf)."""
    engel = []
    for o in ogeler:
        iliski = o.get("relationships", {})
        olay = (iliski.get("appEvent") or {}).get("data")
        if not olay:
            engel.append(o["id"])
    return engel


def eksik_gorseller(gorseller_dil):
    """{dil: [gorsel attr]} → eksik/yarım görsel açıklamaları (saf)."""
    eksik = []
    for dil, liste in gorseller_dil.items():
        turler = {g.get("appEventAssetType"): ((g.get("assetDeliveryState") or {}).get("state") or "")
                  for g in liste}
        for tur in aie.GORSEL_TURLERI:
            if turler.get(tur) not in GORSEL_TAMAM:
                eksik.append(f"{dil} {tur}={turler.get(tur) or 'yok'}")
    return eksik


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("referanslar", nargs="+")
    ap.add_argument("--gonder", action="store_true", help="gerçekten incelemeye gönder")
    args = ap.parse_args()

    asc = aie.Asc()
    app = asc.get("/apps", **{"filter[bundleId]": aie.BUNDLE_ID})["data"]
    if not app:
        sys.exit(f"{aie.BUNDLE_ID} bulunamadı.")
    app_id = app[0]["id"]

    for v in asc.get(f"/apps/{app_id}/appStoreVersions", **{"filter[platform]": "IOS", "limit": 4})["data"]:
        a = v["attributes"]
        durum_s = a.get('appStoreState') or a.get('appVersionState')
        print(f"Sürüm {a.get('versionString')}: {durum_s}")
        # Salt okuma (2026-12-23): mağazadaki Türkçe tanıtım metni.
        if durum_s in ("READY_FOR_SALE", "PREPARE_FOR_SUBMISSION"):
            for lok in asc.get(f"/appStoreVersions/{v['id']}/appStoreVersionLocalizations")["data"]:
                if lok["attributes"].get("locale") == "tr":
                    print(f"  tanıtım metni [tr]: {lok['attributes'].get('promotionalText')}")

    olaylar = {x["attributes"]["referenceName"]: x
               for x in asc.get(f"/apps/{app_id}/appEvents", limit=200)["data"]}
    hedefler = []
    sorun = False
    for ref in args.referanslar:
        x = olaylar.get(ref)
        if x is None:
            print(f"! {ref}: ASC'de yok")
            sorun = True
            continue
        a = x["attributes"]
        durum = a.get("eventState") or ""
        print(f"\n# {ref}: durum {durum}, bağlantı {a.get('deepLink')}, öncelik {a.get('priority')}")
        for t in a.get("territorySchedules") or []:
            print(f"  takvim {t.get('territories')}: yayın {t.get('publishStart')}, "
                  f"etkinlik {t.get('eventStart')} → {t.get('eventEnd')}")
        gorseller = {}
        for lok in asc.get(f"/appEvents/{x['id']}/localizations")["data"]:
            la = lok["attributes"]
            print(f"  [{la['locale']}] {la.get('name')} | {la.get('shortDescription')} | {la.get('longDescription')}")
            gorseller[la["locale"]] = [g["attributes"] for g in
                                       asc.get(f"/appEventLocalizations/{lok['id']}/appEventScreenshots")["data"]]
        eksik = eksik_gorseller(gorseller)
        if eksik:
            print(f"  ! görsel eksik: {', '.join(eksik)}")
            sorun = True
        if durum not in GONDERILEBILIR:
            print(f"  = {ref}: {durum} durumunda, gönderilmeyecek")
            continue
        hedefler.append((ref, x["id"]))

    acik = asc.get("/reviewSubmissions", **{"filter[app]": app_id, "filter[platform]": "IOS",
                                             "filter[state]": ACIK_GONDERIM})["data"]
    bos_taslak = None
    for g in acik:
        ogeler = asc.get(f"/reviewSubmissions/{g['id']}/items", include="appEvent")["data"]
        engel = engel_ogeler(ogeler)
        st = g["attributes"].get("state")
        print(f"\nAçık inceleme gönderimi {g['id']}: {st}, {len(ogeler)} öğe, etkinlik dışı {len(engel)}")
        if st == "READY_FOR_REVIEW" and not ogeler:
            bos_taslak = g["id"]
        elif st == "READY_FOR_REVIEW" and engel:
            print("  ! bu gönderimde sürüm ya da başka öğe var; etkinlik eklenmez")
            sorun = True

    if not hedefler:
        print("\nGönderilecek etkinlik yok.")
        return
    if not args.gonder:
        print(f"\nKuru koşu: gönderilecek {[r for r, _ in hedefler]}. Göndermek için --gonder.")
        if sorun:
            sys.exit(1)
        return
    if sorun:
        sys.exit("Sorun var, hiçbir şey gönderilmedi.")

    yeni = bos_taslak is None
    sid = bos_taslak or asc.post("/reviewSubmissions", {
        "type": "reviewSubmissions", "attributes": {"platform": "IOS"},
        "relationships": {"app": {"data": {"type": "apps", "id": app_id}}},
    })["data"]["id"]
    try:
        for ref, eid in hedefler:
            asc.post("/reviewSubmissionItems", {
                "type": "reviewSubmissionItems",
                "relationships": {
                    "reviewSubmission": {"data": {"type": "reviewSubmissions", "id": sid}},
                    "appEvent": {"data": {"type": "appEvents", "id": eid}},
                },
            })
            print(f"+ {ref}: gönderime eklendi")
        son = asc.patch(f"/reviewSubmissions/{sid}", {
            "type": "reviewSubmissions", "id": sid, "attributes": {"submitted": True},
        })["data"]
    except SystemExit:
        if yeni:
            try:
                asc.patch(f"/reviewSubmissions/{sid}", {
                    "type": "reviewSubmissions", "id": sid, "attributes": {"canceled": True}})
            except SystemExit:
                pass
        raise
    print(f"\n✓ İncelemeye gönderildi: gönderim {sid}, durum {son['attributes'].get('state')}")
    for x in asc.get(f"/apps/{app_id}/appEvents", limit=200)["data"]:
        if x["attributes"]["referenceName"] in dict(hedefler):
            print(f"  {x['attributes']['referenceName']}: {x['attributes'].get('eventState')}")


if __name__ == "__main__":
    main()
