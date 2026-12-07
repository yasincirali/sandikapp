"""asc_gorunurluk_hunisi.topla: Apple TSV satırlarından huni sayıları."""
import os
import sys
import unittest

sys.path.insert(0, os.path.dirname(__file__))
from asc_gorunurluk_hunisi import topla  # noqa: E402


class ToplaTest(unittest.TestCase):
    def test_olay_ve_indirme(self):
        satirlar = [
            {"Event": "Impression", "Counts": "120"},
            {"Event": "Impression", "Counts": "30"},
            {"Event": "Page view", "Counts": "40"},
            {"Download Type": "First-time download", "Source Type": "App Store search", "Campaign": "", "Counts": "6"},
            {"Download Type": "Redownload", "Source Type": "Web referrer", "Campaign": "share_card_app", "Counts": "2"},
            {"Download Type": "Auto-update", "Source Type": "?", "Campaign": "", "Counts": "50"},
        ]
        olay, indirme, kaynak, kampanya = topla(satirlar)
        self.assertEqual(olay["Impression"], 150)
        self.assertEqual(olay["Page view"], 40)
        self.assertEqual(indirme, 8)  # güncelleme sayılmaz
        self.assertEqual(kaynak["App Store search"], 6)
        self.assertEqual(kampanya, {"share_card_app": 2})

    def test_eksik_sutun_kirilmaz(self):
        olay, indirme, _, _ = topla([{"Counts": ""}, {"Event": "Tap"}])
        self.assertEqual(indirme, 0)
        self.assertEqual(olay["Tap"], 0)


if __name__ == "__main__":
    unittest.main()
