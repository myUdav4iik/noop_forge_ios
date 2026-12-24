"""The search's word table (`SearchWordTable`, StrandCore) leads somewhere.

A group takes a word typed in any offered language to its English words. Those only find something when a page or a
setting carries one of them, and nothing at run time says so: a renamed search word would leave "Blutdruck" finding
nothing again. So every group has to land on a row of the iPhone's index.
"""

import re
import unicodedata
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
TABLE = "Packages/StrandCore/Sources/StrandCore/Search/SearchWordTable.swift"
PAGES = "Strand/Data/AppPages.swift"
IOS = ["Strand/Screens/SettingsSearchCatalog.swift"]


def words(text: str) -> str:
    folded = "".join(c for c in unicodedata.normalize("NFKD", text.lower()) if not unicodedata.combining(c))
    return " ".join(re.split(r"[^\w]+", folded)).strip()


def carried(paths: list[str]) -> list[str]:
    return [words(s) for p in paths for s in re.findall(r'"((?:[^"\\]|\\.)*)"', (ROOT / p).read_text(encoding="utf-8"))]


def finds(term: str, rows: list[str]) -> bool:
    end = "" if len(term) >= 5 else " "
    return any(f" {term}{end}" in f" {row} " for row in rows)


def page_words() -> list[str]:
    """The search words of the pages (`AppPages.keywords`)."""
    text = (ROOT / PAGES).read_text(encoding="utf-8")
    body = text[text.index("static func keywords("):text.index("static func searchable(")]
    found = re.findall(r"case \.(\w+): return \[(.*?)\]", body, re.S)
    return [words(s) for _, line in found for s in re.findall(r'"([^"]*)"', line)]


class SearchWordsTest(unittest.TestCase):
    def setUp(self):
        text = (ROOT / TABLE).read_text(encoding="utf-8")
        self.groups = [g.split("|") for g in re.findall(r'\.init\("([^"]+)", de:', text)]

    def test_every_group_lands_on_a_row(self):
        self.assertGreater(len(self.groups), 60)
        ios = carried(IOS) + page_words()
        for group in self.groups:
            terms = [words(t) for t in group]
            self.assertTrue(any(finds(t, ios) for t in terms), f"nothing on the iPhone carries any of {group}")


if __name__ == "__main__":
    unittest.main()
