"""python3 -m unittest tool/asc_etkinlik_gonder_test.py"""
import importlib.util
import pathlib
import unittest

_yol = pathlib.Path(__file__).with_name("asc_etkinlik_gonder.py")
_spec = importlib.util.spec_from_file_location("asc_etkinlik_gonder", _yol)
g = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(g)


def _gorsel(tur, durum):
    return {"appEventAssetType": tur, "assetDeliveryState": {"state": durum}}


class GonderTest(unittest.TestCase):
    def test_surum_ogesi_engel(self):
        ogeler = [{"id": "1", "relationships": {"appEvent": {"data": {"id": "e"}}}},
                  {"id": "2", "relationships": {"appEvent": {"data": None},
                                                "appStoreVersion": {"data": {"id": "v"}}}},
                  {"id": "3", "relationships": {}}]
        self.assertEqual(g.engel_ogeler(ogeler), ["2", "3"])

    def test_yalniz_etkinlik_engel_degil(self):
        self.assertEqual(g.engel_ogeler([{"id": "1", "relationships": {"appEvent": {"data": {"id": "e"}}}}]), [])

    def test_gorseller_tamam(self):
        self.assertEqual(g.eksik_gorseller({"tr": [_gorsel("EVENT_CARD", "COMPLETE"),
                                                   _gorsel("EVENT_DETAILS_PAGE", "UPLOAD_COMPLETE")]}), [])

    def test_eksik_ve_yarim_gorsel(self):
        e = g.eksik_gorseller({"tr": [_gorsel("EVENT_CARD", "AWAITING_UPLOAD")], "en-US": []})
        self.assertIn("tr EVENT_CARD=AWAITING_UPLOAD", e)
        self.assertIn("tr EVENT_DETAILS_PAGE=yok", e)
        self.assertEqual(len(e), 4)


if __name__ == "__main__":
    unittest.main()
