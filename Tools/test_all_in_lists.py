"""The tabs' "All in" lists and the search draw the app's pages from one table (`AppPages`, Strand/Data).

On 2026-12-23 seven pages were found by no search ("Weekly report" among them), because each list was kept by hand. The
names, words, order and colours are the table's now. How a page opens is the app's switch over the ids, which does not
compile when one is missing. The actions of the lists (a sheet of the tab) are handed over by each tab, and that each
tab draws its list at all is up to the page: no compiler checks either.
"""
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent


def read(path) -> str:
    return (ROOT / path).read_text(encoding="utf-8")


def table() -> tuple[set[str], set[str], set[str]]:
    """The table's ids, those that stand in a tab's list, and the actions among them."""
    text = read("Strand/Data/AppPages.swift")
    ids = {i.strip() for line in re.findall(r"^        case ([\w, ]+)$", text[:text.index("var isAction")], re.M) for i in line.split(",")}
    actions = set(re.findall(r"\.(\w+)", re.search(r"var isAction: Bool \{ \[([^\]]+)\]", text)[1]))
    return ids, set(re.findall(r"Row\(id: \.(\w+)", text)), actions


class AllInLists(unittest.TestCase):
    def test_the_table_is_read(self):
        ids, listed, _ = table()
        self.assertGreater(len(listed), 35, "the table was not read")
        self.assertEqual(listed - ids, set(), "a list names a page the table does not have")

    def test_each_action_is_handed_over(self):
        _, listed, actions = table()
        self.assertEqual(actions - listed, set())
        ios = "".join(p.read_text(encoding="utf-8") for p in (ROOT / "StrandiOS/Forge").rglob("*.swift"))
        for action in sorted(actions):
            self.assertRegex(ios, rf"\.{action}: ", f"the iPhone's list would leave out {action}")

    def test_every_tab_draws_its_list(self):
        ios = "".join(p.read_text(encoding="utf-8") for p in (ROOT / "StrandiOS/Forge").rglob("*.swift"))
        for tab in ("today", "training", "nutrition", "sleep", "health"):
            self.assertIn(f"ForgeAllIn.groups(.{tab}", ios)


if __name__ == "__main__":
    unittest.main()
