"""Correcting a night must act on the rows the night itself names, and must never go quiet.

Reported on Discord on 2026-11-21, with the strap log that proves it: a wearer opened the Sleep tab,
corrected the times, pressed save, and nothing happened. No message, no log line, and the night
unchanged on the next open.

His log named the shape without naming the bug:

    Recent 7d (my-whoop, 2026-11-02...2026-11-08): sleep=7/7
    Recent 7d (my-whoop-noop, computed, 2026-11-15...2026-11-21): sleep=6/7

Two lanes. The core builds the night from BOTH (`StoreReader.allSleepSessions`), and his recent nights
are the ones NOOP scores itself. The Android edit then looked the night's blocks up a SECOND time, by
time window, in the imported lane alone - so it found nothing, and three layers in a row swallowed that:
the empty group was dropped by a `takeIf`, the write was wrapped in `runCatching`, and no line was
written anywhere.

The Android half of these guards went with the Android app (2026-12-15). What stays is the shared core and
the iPhone: the core writes the lane the night's own block names, the iPhone editor reads the wearer's clock and
keeps a moved night on its chosen day, and every change writes one log line.
"""

import pathlib
import unittest

ROOT = pathlib.Path(__file__).resolve().parent.parent
CORE_EDIT = ROOT / "Packages/StrandCore/Sources/StrandCore/SleepNightEdit.swift"
SLEEP_VIEW = ROOT / "Strand/Screens/SleepView.swift"
PLANNER = ROOT / "Packages/StrandAnalytics/Sources/StrandAnalytics/SleepGroupEdit.swift"


class SleepEditGuardTest(unittest.TestCase):
    def setUp(self):
        self.core = CORE_EDIT.read_text(encoding="utf-8")
        self.apple = SLEEP_VIEW.read_text(encoding="utf-8")
        self.planner = PLANNER.read_text(encoding="utf-8")

    def test_the_lane_the_block_names_reaches_the_write(self):
        # The planner carries each fragment's device into the rows it builds, and the core resolves a
        # fragment in that lane first. A planner that drops the device leaves the field nil, and the
        # resolution silently falls back to the owner order: it writes the other lane's row and reports
        # success. Before 2026-12-15 the core read the lane off a map keyed by the onset alone, which
        # sent two rows sharing an onset in two lanes to ONE row (a double delete failed the edit).
        # Covered by tests, and pinned here because both failures are invisible in review.
        self.assertIn("deviceId: fragment.deviceId", self.planner)
        self.assertIn("deviceId: carrier.deviceId", self.planner)
        self.assertNotIn("Set(kept.map(\\.startTs))", self.planner,
                         "a kept row must not shelter its onset twin in another lane from being dropped")
        self.assertIn("preferring: fragment.deviceId", self.core)
        self.assertNotIn("lane[fragment.startTs]", self.core)
        self.assertIn("excluding: claimed[fragment.startTs]", self.core,
                      "two fragments sharing an onset must never resolve to one stored row")

    def test_the_pickers_read_the_wearer_s_own_clock(self):
        # NOOP has its own 12/24-hour setting and everything it prints goes through it. A picker that
        # asks the DEVICE instead shows 11:32 PM under a card that says 23:32: one instant, two ways,
        # one screen.
        self.assertIn("AppClock.formattingLocale", self.apple,
                      "a SwiftUI DatePicker asks the environment, so the sheet has to carry the setting")

    def test_the_midnight_rule_leaves_a_chosen_day_alone(self):
        # The iPhone judged a moved night against its RECORDED wake, so a nudge of the time pulled the
        # chosen date back a day under the wearer's hands.
        self.assertIn("if movedToAnotherDay {", self.apple)
        self.assertIn("private var movedToAnotherDay: Bool", self.apple)

    def test_every_sleep_change_writes_one_line(self):
        # The proof of a working undo used to be a database query, because this half wrote nothing. A
        # correction is a handful of taps a week, so the line is always on, as the rare-event rule in
        # AGENTS.md asks.
        repo = (ROOT / "Strand/Data/Repository.swift").read_text(encoding="utf-8")
        self.assertIn("var sleepEditLog: ((String) -> Void)?", repo)
        for what in ('"Sleep edit"', '"Sleep delete"', '"Sleep undo"'):
            self.assertIn(f"logSleepChange({what}", repo)
        app = (ROOT / "Strand/App/AppModel.swift").read_text(encoding="utf-8")
        self.assertIn("repo.sleepEditLog =", app, "a sink nobody wires writes nothing")


if __name__ == "__main__":
    unittest.main()
