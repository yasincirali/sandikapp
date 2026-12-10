"""python3 -m unittest tool/aso_olcum_test.py — saf yardımcılar (ağ yok)."""
import importlib.util
import pathlib
import unittest

_yol = pathlib.Path(__file__).with_name("aso_olcum.py")
_spec = importlib.util.spec_from_file_location("aso_olcum", _yol)
ao = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(ao)


class AsoOlcumTest(unittest.TestCase):
    def test_ortanca_none_atlar(self):
        self.assertEqual(ao.ortanca([45, None, 29]), 29)
        self.assertEqual(ao.ortanca([45, 29, 31]), 31)
        self.assertIsNone(ao.ortanca([None, None]))

    def test_ortanca_tablosu_aralik(self):
        t = ao.ortanca_tablosu({"fon takip": 45, "gümüş": None},
                               [{"fon takip": 29}, {"fon takip": 31}])
        self.assertEqual(t["fon takip"], {"simdi": 45, "ortanca": 31, "aralik": [29, 45]})
        self.assertEqual(t["gümüş"], {"simdi": None, "ortanca": None, "aralik": None})

    def test_yeni_giren_marka_haric(self):
        simdi = {"portföy takip": [{"id": 1, "ad": "A"}, {"id": 2, "ad": "Yeni"}],
                 "sandik": [{"id": 9, "ad": "Oyun"}]}
        onceki = {"portföy takip": [{"id": 1, "ad": "A"}], "sandik": []}
        self.assertEqual(ao.yeni_girenler(simdi, onceki),
                         {"portföy takip": [{"id": 2, "ad": "Yeni"}]})

    def test_onceki_satirlari_okur(self):
        import tempfile, os
        with tempfile.TemporaryDirectory() as d:
            os.makedirs(os.path.join(d, "100"))
            with open(os.path.join(d, "100", "aso.txt"), "w", encoding="utf-8") as f:
                f.write('ASO|app_store|{"fon takip": {"sira": 29, "ilk10": []}}\n')
                f.write('ASO|play|{"sorgular": {}}\n')
            o = ao.onceki_olcumler(d)
            self.assertEqual(ao._sira_listesi(o[0]["app_store"]), {"fon takip": 29})


if __name__ == "__main__":
    unittest.main()
