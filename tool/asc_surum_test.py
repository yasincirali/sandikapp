"""python3 -m unittest tool/asc_surum_test.py"""
import importlib.util
import pathlib
import unittest


def _yukle(ad):
    s = importlib.util.spec_from_file_location(ad, pathlib.Path(__file__).with_name(ad + ".py"))
    m = importlib.util.module_from_spec(s)
    s.loader.exec_module(m)
    return m


h, o = _yukle("asc_surum_hazirla"), _yukle("asc_surum_oku")
g, m = _yukle("asc_surum_gonder"), _yukle("asc_surum_metin")


def _v(no, durum):
    return {"id": no, "attributes": {"versionString": no, "appStoreState": durum}}


class SurumTest(unittest.TestCase):
    def test_yeni_surum(self):
        c, hedef, engel = h.surum_sec([_v("1.1.9", "READY_FOR_SALE"), _v("1.1.11", "READY_FOR_SALE")], "1.1.12")
        self.assertEqual((c["id"], hedef, engel), ("1.1.11", None, None))

    def test_incelemedeki_surum_durdurur(self):
        for d in ("WAITING_FOR_REVIEW", "IN_REVIEW", "PENDING_DEVELOPER_RELEASE"):
            self.assertIsNotNone(h.surum_sec([_v("1.1.11", "READY_FOR_SALE"), _v("1.1.12", d)], "1.1.12")[2])

    def test_acik_surum_kullanilir(self):
        r = h.surum_sec([_v("1.1.11", "READY_FOR_SALE"), _v("1.1.12", "PREPARE_FOR_SUBMISSION")], "1.1.12")
        self.assertEqual((r[1]["id"], r[2]), ("1.1.12", None))

    def test_dolu_alana_dokunulmaz(self):
        self.assertEqual(h.eksik_alanlar({"description": "a", "keywords": "k"}, {"description": "elle", "keywords": None}),
                         {"keywords": "k"})

    def test_sifre_ve_telefon_cikmaz(self):
        r = o.inceleme_ozeti({"demoAccountPassword": "gizli1", "contactPhone": "+90", "notes": "password: gizli1 ok"})
        self.assertNotIn("gizli1", str(r))
        self.assertNotIn("+90", str(r))
        self.assertTrue(r["demoAccountPassword_dolu"])

    def test_gonderim_engelleri(self):
        sur = {"appStoreState": "PREPARE_FOR_SUBMISSION", "releaseType": "AFTER_APPROVAL"}
        dil = [{"locale": "tr", "description": "a", "keywords": "k", "supportUrl": "u", "whatsNew": "n"}]
        yas = {"sharedLocation": False, "datingAndRelationships": False}
        self.assertEqual(g.engeller(sur, "7", "7", yas, [], dil), [])
        self.assertEqual(len(g.engeller(sur, "7", "7", {}, [], dil)), 2)
        self.assertEqual(len(g.engeller({**sur, "releaseType": "MANUAL"}, "6", "7", yas, ["IN_REVIEW"], dil)), 3)
        self.assertEqual(g.engeller(sur, "7", "7", yas, [], [{**dil[0], "whatsNew": None}]), ["tr whatsNew boş"])

    def test_metinler_sinirda_ve_baglantilar_yerinde(self):
        x = m.metinler()
        self.assertTrue(x["tr"]["surum"]["description"].endswith("/terms/"))
        self.assertTrue(x["en-US"]["surum"]["description"].endswith("/terms-en/"))


if __name__ == "__main__":
    unittest.main()
