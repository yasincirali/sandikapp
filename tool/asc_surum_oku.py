"""App Store Connect'teki sürüm sayfasını bütün alanlarıyla okur (SALT OKUMA).

Neden (yasin 2026-12-27, "asc review sayfası oluştur ... doğru verilerle"):
yeni sürümün alanları tahminle değil, yayındaki sürümden ve koddan
doldurulsun. `asc_durum` lane'i yalnız durumları yazar; burada metinler,
görseller, inceleme bilgisi, abonelikler ve açık gönderimler de okunur.

Repo ve iş günlükleri HERKESE AÇIK: inceleme iletişim bilgisi günlüğe
basılmaz. Tüm okuma `--anahtar` ile verilen açık anahtarla şifrelenip günlüğe
`ASC>` satırları olarak yazılır (yapıt deposu bulut oturumuna kapalı); açık
yalnız sayılar düşer. Demo hesabın şifresi hiç alınmaz,
yalnız "dolu mu" bilgisi tutulur.

    python tool/asc_surum_oku.py --anahtar <base64 PEM> [--gorsel]
"""
import argparse
import base64
import gzip
import importlib.util
import json
import os
import re
import sys

import requests

_yol = os.path.join(os.path.dirname(os.path.abspath(__file__)), "asc_in_app_events.py")
_spec = importlib.util.spec_from_file_location("asc_in_app_events", _yol)
aie = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(aie)

SIFRE_KALIBI = re.compile(
    r"((?:şifre\w*|sifre\w*|parola\w*|password|passcode|pw)\s*(?:is|:|=|-)?\s*)(\S+)", re.I)


def notu_maskele(metin):
    """İnceleme notunda şifreye benzeyen parçayı gizler (saf)."""
    return SIFRE_KALIBI.sub(lambda m: m.group(1) + "[gizlendi]", metin or "")


def inceleme_ozeti(a):
    """appStoreReviewDetail → şifresiz, telefonsuz kopya (saf)."""
    c = dict(a)
    sifre = c.pop("demoAccountPassword", None)
    c["demoAccountPassword_dolu"] = bool(sifre)
    tel = c.pop("contactPhone", None)
    c["contactPhone_dolu"] = bool(tel)
    c["notes"] = notu_maskele(c.get("notes"))
    if sifre and sifre in c["notes"]:
        c["notes"] = c["notes"].replace(sifre, "[gizlendi]")
    return c


class Okuyucu:
    def __init__(self):
        self.asc = aie.Asc()
        self.hatalar = []

    def al(self, yol, **p):
        """Hata verirse durmaz; hatayı kaydeder ve None döner."""
        r = self.asc.s.get(f"{aie.API}{yol}", params=p, timeout=30)
        if r.status_code >= 400:
            self.hatalar.append(f"{yol} → {r.status_code}: {r.text[:300]}")
            return None
        return r.json() if r.content else {}

    def liste(self, yol, **p):
        c = self.al(yol, **p)
        return (c or {}).get("data") or []

    def attr(self, yol, **p):
        c = self.al(yol, **p)
        d = (c or {}).get("data")
        return ({"id": d["id"], **d.get("attributes", {})}) if d else None


def dil_oku(o, lok, gorsel):
    s = {"id": lok["id"], **lok["attributes"]}
    s["gorseller"], s["onizlemeler"] = {}, {}
    if gorsel:
        for k in o.liste(f"/appStoreVersionLocalizations/{lok['id']}/appScreenshotSets"):
            s["gorseller"][k["attributes"]["screenshotDisplayType"]] = [
                x["attributes"] for x in o.liste(f"/appScreenshotSets/{k['id']}/appScreenshots", limit=50)]
        for k in o.liste(f"/appStoreVersionLocalizations/{lok['id']}/appPreviewSets"):
            s["onizlemeler"][k["attributes"]["previewType"]] = [
                x["attributes"] for x in o.liste(f"/appPreviewSets/{k['id']}/appPreviews", limit=50)]
    return s


def oku(o):
    app = o.liste("/apps", **{"filter[bundleId]": aie.BUNDLE_ID})[0]
    aid = app["id"]
    c = {"uygulama": {"id": aid, **app["attributes"]}}

    c["bilgiler"] = []
    for i in o.liste(f"/apps/{aid}/appInfos"):
        k = {"id": i["id"], **i["attributes"]}
        k["yas"] = o.attr(f"/appInfos/{i['id']}/ageRatingDeclaration")
        for ad in ("primaryCategory", "secondaryCategory"):
            v = o.al(f"/appInfos/{i['id']}/{ad}")
            k[ad] = ((v or {}).get("data") or {}).get("id")
        k["diller"] = [x["attributes"] for x in o.liste(f"/appInfos/{i['id']}/appInfoLocalizations")]
        c["bilgiler"].append(k)

    c["surumler"] = []
    ilk = True
    for v in o.liste(f"/apps/{aid}/appStoreVersions", limit=20, **{"filter[platform]": "IOS"}):
        a = v["attributes"]
        k = {"id": v["id"], **a}
        durum = a.get("appStoreState")
        b = o.al(f"/appStoreVersions/{v['id']}/build")
        k["build"] = (((b or {}).get("data") or {}).get("attributes") or {}).get("version")
        # Ayrıntı: hazırlanan/incelenen sürümler ve en yeni yayınlanmış olan.
        # (ASC eski sürümleri de READY_FOR_SALE döndürüyor; liste en yeni önce.)
        yayinda = durum in ("READY_FOR_SALE", "REPLACED_WITH_NEW_VERSION", "REMOVED_FROM_SALE")
        if not yayinda or ilk:
            ilk = ilk and not yayinda
            k["diller"] = [dil_oku(o, l, True) for l in
                           o.liste(f"/appStoreVersions/{v['id']}/appStoreVersionLocalizations")]
            r = o.attr(f"/appStoreVersions/{v['id']}/appStoreReviewDetail")
            k["inceleme"] = inceleme_ozeti(r) if r else None
            if r:
                k["inceleme_ekleri"] = [x["attributes"].get("fileName") for x in
                                        o.liste(f"/appStoreReviewDetails/{r['id']}/appStoreReviewAttachments")]
            k["asamali"] = o.attr(f"/appStoreVersions/{v['id']}/appStoreVersionPhasedRelease")
            k["deneyler"] = [x["attributes"] for x in
                             o.liste(f"/appStoreVersions/{v['id']}/appStoreVersionExperimentsV2")]
        else:
            k["diller"] = [dil_oku(o, l, False) for l in
                           o.liste(f"/appStoreVersions/{v['id']}/appStoreVersionLocalizations")]
        c["surumler"].append(k)

    c["buildler"] = []
    y = o.al("/builds", limit=12, sort="-uploadedDate", include="preReleaseVersion",
             **{"filter[app]": aid}) or {}
    on = {x["id"]: x["attributes"].get("version") for x in y.get("included", [])
          if x["type"] == "preReleaseVersions"}
    for b in y.get("data", []):
        p = ((b["relationships"].get("preReleaseVersion") or {}).get("data") or {}).get("id")
        c["buildler"].append({"id": b["id"], "surum": on.get(p), **{
            k: b["attributes"].get(k) for k in
            ("version", "uploadedDate", "processingState", "expired", "usesNonExemptEncryption",
             "buildAudienceType", "minOsVersion")}})

    c["gonderimler"] = []
    for g in o.liste("/reviewSubmissions", limit=20, **{"filter[app]": aid, "filter[platform]": "IOS"}):
        ogeler = o.al(f"/reviewSubmissions/{g['id']}/items", include="appEvent,appStoreVersion") or {}
        c["gonderimler"].append({"id": g["id"], **g["attributes"], "ogeler": [
            {"durum": x["attributes"].get("state"),
             "tur": [t for t, r in x.get("relationships", {}).items() if (r or {}).get("data")]}
            for x in ogeler.get("data", [])]})

    c["abonelikler"] = []
    for g in o.liste(f"/apps/{aid}/subscriptionGroups"):
        for s in o.liste(f"/subscriptionGroups/{g['id']}/subscriptions"):
            k = {"grup": g["attributes"].get("referenceName"), **s["attributes"]}
            k["diller"] = [x["attributes"] for x in o.liste(f"/subscriptions/{s['id']}/subscriptionLocalizations")]
            k["tanitim_teklifi"] = [x["attributes"] for x in
                                    o.liste(f"/subscriptions/{s['id']}/introductoryOffers", limit=3)]
            c["abonelikler"].append(k)
    c["iap"] = [x["attributes"] for x in o.liste(f"/apps/{aid}/inAppPurchasesV2", limit=50)]
    c["etkinlikler"] = [{k: x["attributes"].get(k) for k in ("referenceName", "eventState")}
                        for x in o.liste(f"/apps/{aid}/appEvents", limit=50)]
    c["ozel_sayfalar"] = [x["attributes"] for x in o.liste(f"/apps/{aid}/appCustomProductPages")]
    c["erisilebilirlik"] = [x["attributes"] for x in o.liste(f"/apps/{aid}/accessibilityDeclarations")]
    c["okuma_hatalari"] = o.hatalar
    return c


def gorselleri_indir(c):
    """Her dilin en büyük iPhone setini küçük boyda indirir (saf okuma)."""
    g = {}
    for v in c["surumler"]:
        for d in v.get("diller", []):
            turler = sorted(t for t in d.get("gorseller", {}) if t.startswith("APP_IPHONE"))
            if not turler:
                continue
            tur = "APP_IPHONE_67" if "APP_IPHONE_67" in turler else turler[-1]
            for i, x in enumerate(d["gorseller"][tur], 1):
                ia = x.get("imageAsset") or {}
                if not ia.get("templateUrl"):
                    continue
                w = 380
                h = round(w * ia["height"] / ia["width"])
                r = requests.get(ia["templateUrl"].replace("{w}", str(w)).replace("{h}", str(h))
                                 .replace("{f}", "jpg"), timeout=30)
                if r.ok:
                    g[f"{v['versionString']}_{d['locale']}_{tur}_{i:02d}.jpg"] = base64.b64encode(r.content).decode()
    return g


def sifrele(veri, anahtar_b64):
    from cryptography.fernet import Fernet
    from cryptography.hazmat.primitives import hashes, serialization
    from cryptography.hazmat.primitives.asymmetric import padding
    acik = serialization.load_pem_public_key(base64.b64decode(anahtar_b64))
    k = Fernet.generate_key()
    dolgu = padding.OAEP(mgf=padding.MGF1(hashes.SHA256()), algorithm=hashes.SHA256(), label=None)
    return json.dumps({"k": base64.b64encode(acik.encrypt(k, dolgu)).decode(),
                       "v": Fernet(k).encrypt(veri).decode()})


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("--anahtar", required=True)
    ap.add_argument("--gorsel", action="store_true")
    a = ap.parse_args()
    c = oku(Okuyucu())
    for v in c["surumler"][:4]:
        print(f"Sürüm {v['versionString']}: {v.get('appStoreState')} build={v['build']}")
    print(f"build {len(c['buildler'])}, gönderim {len(c['gonderimler'])}, okuma hatası {len(c['okuma_hatalari'])}")
    c["resimler"] = gorselleri_indir(c) if a.gorsel else {}
    s = sifrele(gzip.compress(json.dumps(c, ensure_ascii=False).encode()), a.anahtar)
    for i in range(0, len(s), 8000):
        print("ASC>" + s[i:i + 8000])


if __name__ == "__main__":
    sys.exit(main())
