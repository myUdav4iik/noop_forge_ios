"""One demo person, from the shared dataset.

The demo days are seeded by `DemoDataset` in the shared core. The account's body lives in the profile prefs, not
in the store, so the app writes it itself; the figures must still come from the one shared dataset. A literal age,
height or weight here would be a second person: a different calorie goal, different heart-rate zones and a
different body age from the same history. (Until 2026-12-15 this also held the Android demo build to the same
account; that app is gone.)

It runs on the `tools-python` leg, which has no path filter, because it reads product source.
"""
import re
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
DEMO_PERSON = ROOT / "Strand/Data/DemoPerson.swift"


class OneDemoPersonTests(unittest.TestCase):

    def test_the_profile_comes_from_the_shared_dataset(self):
        self.assertIn("DemoDataset.person(", DEMO_PERSON.read_text(encoding="utf-8"))

    def test_no_body_of_its_own(self):
        """Only the shared dataset may name the figures. A literal here is a second person."""
        source = DEMO_PERSON.read_text(encoding="utf-8")
        body = "\n".join(line.split("//")[0] for line in source.splitlines()
                         if not line.lstrip().startswith(("*", "/*", "///", "//")))
        numbers = re.findall(r"(?<![\w.])\d{2,}(?![\w.])", body)
        self.assertEqual([], numbers, f"{DEMO_PERSON.relative_to(ROOT)} names a figure of its own: {numbers}")

    def test_a_profile_somebody_has_filled_in_is_refused(self):
        apple = DEMO_PERSON.read_text(encoding="utf-8")
        self.assertIn("applyIfUnset", apple)
        self.assertRegex(apple, r"saidKeys\.allSatisfy\(\{ defaults\.object\(forKey: \$0\) == nil \}\)")
        # The height and the cohort, never the age or the weight: those two the app writes by itself on a
        # profile nobody has touched, so a guard built on them refuses every time.
        self.assertIn('static let saidKeys = ["profile.heightCm", "profile.sex"]', apple)

    def test_it_is_actually_called(self):
        """A writer nothing calls leaves the demo exactly as empty as before."""
        app_model = (ROOT / "Strand/App/AppModel.swift").read_text(encoding="utf-8")
        self.assertIn("DemoPerson.applyIfUnset(to: profile)", app_model)


if __name__ == "__main__":
    unittest.main()
