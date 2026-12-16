#!/usr/bin/env python3
"""What the strap-log export is allowed to read.

The export is a diagnostic. It must not be able to take the app down, and it must not read a window it
is going to throw away. Two exports a tester took after a merge died out of memory (#53, finding 4): the
WHOOP 4 skin-temperature device anchor was read without a row limit over fourteen days - about 1.2 million
rows on a 5/MG - and then dropped, because the anchor is a WHOOP 4 concept. (That was the Android export,
removed with the Android app on 2026-12-15; the Apple export carries the same limit and is held to it here.)

Source assertions rather than a run: the fault is not in a value the code computes, it is in which rows
it asks for, and nothing an export returns says how much it read. These run on the unfiltered
`tools-python` leg, so an edit to the file is seen by the gate that is about it.

Run with::

    python3 Tools/test_diagnostics_reads.py
"""

from __future__ import annotations

import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]

APPLE = ROOT / "Strand/System/DebugDataDiagnostics.swift"

#: The window the export reads for the anchor.
ANCHOR_WINDOW_LIMIT = "200_000"


class SkinTempAnchorWindowTest(unittest.TestCase):

    def setUp(self) -> None:
        self.apple = APPLE.read_text(encoding="utf-8")

    def test_the_limit_is_named(self) -> None:
        self.assertIn(f"skinTempAnchorWindowLimit = {ANCHOR_WINDOW_LIMIT}", self.apple)

    def test_the_anchor_window_is_read_with_the_named_limit(self) -> None:
        self.assertRegex(self.apple, r"limit:\s*skinTempAnchorWindowLimit")

    def test_the_anchor_window_is_not_read_under_a_5_mg(self) -> None:
        """The anchor is a WHOOP 4 concept. Reading it under any other family is pure waste, and on a
        5/MG the waste is the largest window in the store."""
        apple_read = self._enclosing_lines(self.apple, "skinTempAnchorWindowLimit", back=6)
        self.assertIn("family == .whoop4", apple_read,
                      "the anchor read must sit inside the WHOOP 4 branch, not before it")

    @staticmethod
    def _enclosing_lines(source: str, needle: str, back: int) -> str:
        lines = source.splitlines()
        hits = [i for i, line in enumerate(lines) if needle in line]
        assert hits, f"{needle} not found"
        last = hits[-1]
        return "\n".join(lines[max(0, last - back):last + 1])


if __name__ == "__main__":
    unittest.main()
