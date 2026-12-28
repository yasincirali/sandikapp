"""Hazırlanan sürümü App Store incelemesine gönderir.

Yasin 2026-12-28: "Sandığı reviewe gönderebiliriz", "Otomatik release olsun
onaylanınca". Varsayılan KURU koşu yalnız engelleri yazar; `--gonder` ister.
Yaş soruları geliştiricinin beyanıdır: burada yazılmaz, boşsa DURULUR.
Gönderime yalnız bu sürüm eklenir; etkinliklere dokunulmaz.

    python tool/asc_surum_gonder.py 1.1.12 1785274770 [--gonder]
"""
import argparse
import importlib.util
import os
import sys

_yol = os.path.join(os.path.dirname(os.path.abspath(__file__)), "asc_in_app_events.py")
_spec = importlib.util.spec_from_file_location("asc_in_app_events", _yol)
aie = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(aie)

YAS_YENI = ("sharedLocation", "datingAndRelationships")
ACIK = "READY_FOR_REVIEW,WAITING_FOR_REVIEW,IN_REVIEW,UNRESOLVED_ISSUES"


def engeller(surum, build, beklenen_build, yas, acik_gonderim, diller):
    """Göndermeyi engelleyenlerin listesi (saf)."""
    e = []
    if surum.get("appStoreState") != "PREPARE_FOR_SUBMISSION":
        e.append(f"sürüm durumu {surum.get('appStoreState')}")
    if surum.get("releaseType") != "AFTER_APPROVAL":
        e.append(f"yayın seçeneği {surum.get('releaseType')}")
    if build != beklenen_build:
        e.append(f"seçili derleme {build}")
    e += [f"yaş sorusu boş: {k}" for k in YAS_YENI if yas.get(k) is None]
    if acik_gonderim:
        e.append(f"açık inceleme gönderimi var: {acik_gonderim}")
    for d in diller:
        e += [f"{d['locale']} {k} boş" for k in ("description", "keywords", "supportUrl", "whatsNew") if not d.get(k)]
    return e


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("surum")
    ap.add_argument("build")
    ap.add_argument("--gonder", action="store_true")
    a = ap.parse_args()
    asc = aie.Asc()
    app_id = asc.get("/apps", **{"filter[bundleId]": aie.BUNDLE_ID})["data"][0]["id"]
    v = [x for x in asc.get(f"/apps/{app_id}/appStoreVersions", limit=50, **{"filter[platform]": "IOS"})["data"]
         if x["attributes"]["versionString"] == a.surum]
    if len(v) != 1:
        sys.exit(f"DUR: {a.surum} bulunamadı")
    v = v[0]
    build = ((asc.get(f"/appStoreVersions/{v['id']}/build").get("data") or {}).get("attributes") or {}).get("version")
    info = [x for x in asc.get(f"/apps/{app_id}/appInfos")["data"]
            if x["attributes"]["appStoreState"] == "PREPARE_FOR_SUBMISSION"]
    yas = asc.get(f"/appInfos/{info[0]['id']}/ageRatingDeclaration")["data"]["attributes"] if info else {}
    acik = [g["attributes"]["state"] for g in
            asc.get("/reviewSubmissions", **{"filter[app]": app_id, "filter[platform]": "IOS",
                                             "filter[state]": ACIK})["data"]]
    diller = [x["attributes"] for x in asc.get(f"/appStoreVersions/{v['id']}/appStoreVersionLocalizations")["data"]]
    e = engeller(v["attributes"], build, a.build, yas, acik, diller)
    print(f"{a.surum}: {v['attributes']['appStoreState']}, derleme {build}, yayın {v['attributes']['releaseType']}, "
          f"diller {sorted(d['locale'] for d in diller)}")
    for x in e:
        print("ENGEL " + x)
    if not a.gonder:
        print("Kuru koşu, gönderilmedi.")
        return
    if e:
        sys.exit("DUR: gönderilmedi.")

    sid = asc.post("/reviewSubmissions", {
        "type": "reviewSubmissions", "attributes": {"platform": "IOS"},
        "relationships": {"app": {"data": {"type": "apps", "id": app_id}}}})["data"]["id"]
    try:
        asc.post("/reviewSubmissionItems", {
            "type": "reviewSubmissionItems",
            "relationships": {"reviewSubmission": {"data": {"type": "reviewSubmissions", "id": sid}},
                              "appStoreVersion": {"data": {"type": "appStoreVersions", "id": v["id"]}}}})
        son = asc.patch(f"/reviewSubmissions/{sid}", {
            "type": "reviewSubmissions", "id": sid, "attributes": {"submitted": True}})["data"]
    except SystemExit:
        # Yarım gönderim bırakma: gönderilmemiş taslak iptal edilir.
        try:
            asc.patch(f"/reviewSubmissions/{sid}", {
                "type": "reviewSubmissions", "id": sid, "attributes": {"canceled": True}})
        except SystemExit:
            print("Yarım gönderim taslağı kaldı, elle bakılmalı.")
        raise
    d = asc.get(f"/appStoreVersions/{v['id']}")["data"]["attributes"]["appStoreState"]
    print(f"✓ Gönderildi: gönderim {son['attributes'].get('state')}, sürüm {d}")


if __name__ == "__main__":
    main()
