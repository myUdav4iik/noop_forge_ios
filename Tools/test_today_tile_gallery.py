"""Today's tile gallery (`TileMeasures.all`): every measure names where it is read from, and the decisions about
one measure (its colour, its goal, how its wide card speaks) are made once, in the shared code.

Until 2026-12-15 this also compared the iPhone's gallery with Android's, which had drifted once (2026-11-18);
the Android app is gone, so what stays are the checks on the iPhone and the shared tables.

It runs on the `tools-python` leg, which has no path filter, because what it reads is product source and no
path list describes its inputs (the #1691 lesson).
"""
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
SWIFT = ROOT / "Strand/Data/TileHistory.swift"
APPLE_WIDGETS = ROOT / "StrandiOS/Forge/ForgeTodayWidgets.swift"


def swift_rows() -> list[tuple[str, str, str]]:
    """`TileMeasures.all` as (key, source, section), in source order."""
    text = SWIFT.read_text(encoding="utf-8")
    start = text.index("static let all: [(key: String, source: String, section: Section)] = [")
    body = text[start:text.index("\n    ]", start)]
    sources = {"MetricResolver.whoopSource": "my-whoop",
               "MetricResolver.appleHealthSource": "apple-health",
               "MetricResolver.healthConnectSource": "health-connect"}
    rows = []
    for key, source, section in re.findall(r'\("([a-z0-9_]+)",\s*([^,]+),\s*\.([a-z]+)\)', body):
        source = source.strip()
        rows.append((key, sources.get(source, source.strip('"')), section))
    return rows


def swift_pairs() -> list[tuple[str, str]]:
    return [(key, source) for key, source, _ in swift_rows()]


class TodayTileGalleryTests(unittest.TestCase):

    def test_every_entry_names_a_source(self):
        rows = swift_pairs()
        self.assertGreaterEqual(len(rows), 20, "TileMeasures.all did not parse")
        for key, source in rows:
            self.assertTrue(source, f"{key} has no source to read from")
            self.assertNotIn(" ", source, f"{key}'s source did not parse: {source!r}")

    def test_the_measures_that_are_read_from_somewhere_else_keep_their_source(self):
        """The three the strap does not carry. A weight read under the strap's source comes back empty."""
        sources = dict(swift_pairs())
        self.assertEqual(sources["weight"], "noop-weight")
        self.assertEqual(sources["active_kcal"], "apple-health")
        self.assertEqual(sources["calories_in"], "nutrition-csv")

    def test_protein_is_the_measure_whose_goal_is_resolved(self):
        swift = (ROOT / "Strand/Data/MeasureFacts.swift").read_text(encoding="utf-8")
        body = swift[swift.index("static func resolvesItsTarget"):]
        self.assertEqual(["protein_g"], re.findall(r'"([a-z0-9_]+)"', body[:body.index("\n")]))

    def test_the_tile_asks_the_one_resolver_for_that_goal(self):
        """The day's goal comes from the one resolver (`FoodTargets.dayGoal`, behind the Nutrition reading),
        which is why the Food page, the Nutrition tile and this tile cannot name three different goals."""
        apple = APPLE_WIDGETS.read_text(encoding="utf-8")
        self.assertIn("MeasureFacts.resolvesItsTarget(forKey: key)", apple)
        self.assertIn("ForgeNutritionReading.load(repo: repo, profile: profile)?.proteinGoal", apple)

    def test_the_wide_tile_draws_no_second_reading_of_the_usual(self):
        """The row-wide chart states the usual and the range in its caption, from one resolver; a dashed mean
        derived from the plotted points would be a second answer to the same question."""
        apple = APPLE_WIDGETS.read_text(encoding="utf-8")
        wide = apple[apple.index("private func wideChart"):]
        wide = wide[:wide.index("\n    /// ")]
        self.assertNotIn("baselineValue", wide, "the wide chart passes no dashed reference")

    def test_the_colours_come_from_the_shared_table(self):
        """WHICH colour a measure is drawn in is one decision, in the shared table: a second table on the
        screen once drew Charge, Effort and Rest in the plain accent because it never listed them."""
        shared = SWIFT.read_text(encoding="utf-8")
        table = shared[shared.index("static func tint(forKey key: String) -> Tint"):]
        table = table[:table.index("\n    }")]
        named = set(re.findall(r'"([a-z0-9_]+)"', table))
        self.assertIn("recovery", named)
        self.assertIn("protein_g", named)
        apple = APPLE_WIDGETS.read_text(encoding="utf-8")
        body = apple[apple.index("static func tint(_ key: String) -> Color"):]
        body = body[:body.index("\n    }")]
        self.assertIn("TileMeasures.tint(forKey: key)", body)
        self.assertEqual([], re.findall(r'case "([a-z0-9_]+)"', body),
                         "the screen maps names to colours, it does not name measures")

    def test_a_day_totals_caption_describes_the_week_its_bars_draw(self):
        """The row-wide card's caption is scoped to the window its picture covers. A day total draws seven
        bars; the usual-and-range line is read over thirty readings, so it would name two ends the reader
        cannot find."""
        apple = APPLE_WIDGETS.read_text(encoding="utf-8")
        caption = apple[apple.index("static func wideCaption("):]
        caption = caption[:caption.index("\n    }")]
        self.assertRegex(caption, r"guard isDayTotal\(key\) else \{\s*return summaryLine\(")
        self.assertIn("facts.weekAverage", caption)


if __name__ == "__main__":
    unittest.main()
