"""One gesture, one meaning: pull down and every connected source is asked.

The gesture is older than the new design. The classic Today screen has synced the strap on a pull for
a long time. The new design kept the pull on the four tabs but left it re-reading the store, so the
gesture fetched nothing. What looks like a bit of interaction is a capability: with it a wearer can fetch
now, without it they wait for an interval to pass. Nothing in a compile, a unit test or a review catches
its loss, so the four tabs a connected source feeds are pinned here, and they go through the one shared
rule set (`ConnectedSourceRefresh`) rather than each deciding for itself who may be asked, how often, and
what the one line says. (Until 2026-12-15 this also held the Android tabs to the same gesture.)
"""

import pathlib
import unittest

ROOT = pathlib.Path(__file__).resolve().parent.parent

#: The tabs a connected source feeds. Trends and More are not here: nothing fetches for them.
TABS = ("Today", "Training", "Sleep", "Health")
REFRESHER = ROOT / "StrandiOS/Forge/ForgeConnectedRefresh.swift"


class PullToRefreshGuardTest(unittest.TestCase):
    def test_the_tabs_carry_the_gesture(self):
        """Asserted with `assertTrue`, not `assertIn`: a failing `assertIn` prints the whole haystack, and
        a thousand-line Swift file in a test report hides the one sentence that says what broke.
        """
        self.assertTrue(REFRESHER.exists(), "there is no shared refresher")
        text = REFRESHER.read_text(encoding="utf-8")
        self.assertTrue("ConnectedSourceRefresh" in text, "the gesture must read the shared rules")
        # Asserted on the SCREENS rather than on a wrapper of our own, and that is the lesson of the
        # evening this cost: these four views already carried a `.refreshable` that re-read the store,
        # and an outer modifier added above them never fired, because the inner gesture wins. Five pulls
        # on the owner's iPhone did nothing and wrote nothing. A guard that asserts a wrapper exists
        # would have been green through all five.
        for tab in TABS:
            with self.subTest(tab=tab):
                view = ROOT / f"StrandiOS/Forge/Forge{tab}View.swift"
                self.assertTrue(view.exists(), f"the {tab} tab's view is gone")
                body = view.read_text(encoding="utf-8")
                self.assertTrue("ForgeConnectedRefresh.shared.pull()" in body,
                                f"the {tab} tab's pull re-reads the store without asking any source")
                self.assertTrue("ForgeRefreshStrips()" in body,
                                f"the {tab} tab pulls but says nothing about what came of it")

    def test_a_pull_says_it_is_still_asking(self):
        self.assertTrue("fetching" in REFRESHER.read_text(encoding="utf-8"),
                        "nothing is shown while a pull is asking, only the system's spinner")

    def test_a_source_that_declined_is_attributed(self):
        """A refusal nobody can attribute is the whole AGENTS.md diagnostic rule, and it cost an evening.

        Three pulls in a row told the owner that Apple Health and Hevy "could not be reached". One was
        his own 183-day import still holding the bridge; the other was a key Hevy itself rejects. Both
        answers were a bare false that no line anywhere turned into a reason.
        """
        wiring = (ROOT / "StrandiOS/App/StrandiOSApp.swift").read_text(encoding="utf-8")
        self.assertTrue("declined" in wiring, "a source can refuse a pull without saying why")
        self.assertTrue("lastRefusal" in wiring,
                        "the health hook throws away the attributed reason and keeps the bare false")
        # And a source that is not set up at all is left OUT of the line rather than named as a failure:
        # telling a wearer that Hevy could not be reached when they never connected it is a complaint about
        # a service they do not use (owner, 2026-11-22).
        self.assertTrue("notAvailable" in REFRESHER.read_text(encoding="utf-8"),
                        "the line can only say 'brought' or 'could not be reached'")

    def test_the_line_names_the_three_outcomes(self):
        text = REFRESHER.read_text(encoding="utf-8")
        for needle in ("up to date", "Fetched", "could not be reached"):
            self.assertTrue(needle in text, f"the refresh line is missing {needle!r}")


if __name__ == "__main__":
    unittest.main()
