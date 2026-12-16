"""The pure logic of the page capture (Tools/screens): the artifact layout and manifest, and the language lists.
No device."""
from __future__ import annotations

import json
import sys
import tempfile
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent))

from screens import languages, layout  # noqa: E402


class Layout(unittest.TestCase):
    def capture(self, appearance, rows):
        return {"appearance": appearance, "status": "ok", "error": None, "end": "stable",
                "viewports": [{"index": i + 1, "png": layout.viewport_png(appearance, i + 1),
                               "texts": [{"text": r, "source": "text", "bounds": [0, 0, 1, 1]} for r in vp]}
                              for i, vp in enumerate(rows)]}

    def test_union_is_first_seen_order_without_duplicates(self):
        union = layout.union_texts([self.capture("light", [["A", "B"], ["B", "C"]]), self.capture("dark", [["C", "D"]])])
        self.assertEqual([(t["text"], t["first"]) for t in union], [("A", "light-01"), ("B", "light-01"),
                                                                    ("C", "light-02"), ("D", "dark-01")])

    def test_manifest_pairs_platforms_per_page_and_language(self):
        page = {"id": "tab:today", "title": "Today", "group": "today"}
        other = {"id": "goals", "title": "Goals", "group": "goals"}
        with tempfile.TemporaryDirectory() as tmp:
            run = Path(tmp) / "r1"
            for platform in ("ios", "android"):
                layout.write_page(run, layout.page_record(page, platform, "de", [self.capture("light", [["A"]])]))
            layout.write_page(run, layout.page_record(other, "android", "de", [], same_as="tab:today"))
            (run / "ios/de/broken").mkdir(parents=True)
            (run / "ios/de/broken/texts.json").write_text("{", encoding="utf-8")
            manifest = json.loads(layout.write_manifest(run).read_text(encoding="utf-8"))
        self.assertEqual(manifest["run"], "r1")
        self.assertIn("demo seed", manifest["note"])
        self.assertEqual(manifest["platforms"], ["android", "ios"])
        pair = next(p for p in manifest["pairs"] if p["page"] == "tab:today")
        self.assertEqual((pair["ios"], pair["android"]), ("ios/de/tab_today", "android/de/tab_today"))
        today = next(e for e in manifest["entries"] if e.get("dir") == "android/de/tab_today")
        self.assertEqual(today["pngs"], ["android/de/tab_today/light-01.png"])
        self.assertEqual(today["status"], "ok")
        goals = next(e for e in manifest["entries"] if e.get("page") == "goals")
        self.assertEqual((goals["same_as"], goals["status"]), ("tab:today", "empty"))
        self.assertIn("error", next(e for e in manifest["entries"] if e.get("dir") == "ios/de/broken"))


class Languages(unittest.TestCase):
    def test_platform_lists(self):
        ios = languages.for_platform("ios")
        self.assertEqual(ios[0], "en")
        self.assertTrue({"de", "ru", "pl", "zh", "pt-PT", "zh-Hant"} <= set(ios))
        self.assertEqual(languages.for_platform("ios", pseudo=True)[-1], languages.PSEUDO_IOS)
        with self.assertRaises(ValueError):
            languages.for_platform("android")

    def test_resolve(self):
        self.assertEqual(languages.resolve("de, ru", "ios"), ["de", "ru"])
        self.assertEqual(languages.resolve("de", "ios", pseudo=True), ["de", languages.PSEUDO_IOS])
        with self.assertRaises(ValueError):
            languages.resolve("xx", "ios")

    def test_ios_arguments(self):
        self.assertEqual(languages.ios_language_args("zh"), ["-AppleLanguages", "(zh-Hans)", "-AppleLocale", "zh_CN"])
        self.assertEqual(languages.ios_language_args("pt-PT")[:2], ["-AppleLanguages", "(pt-PT)"])
        pseudo = languages.ios_language_args(languages.PSEUDO_IOS)
        self.assertIn("-NSDoubleLocalizedStrings", pseudo)
        self.assertIn("-NSShowNonLocalizedStrings", pseudo)


if __name__ == "__main__":
    unittest.main()
