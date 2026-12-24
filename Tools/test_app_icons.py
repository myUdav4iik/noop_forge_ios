"""The app icons on offer: the picker (`AppIconChoice`), the names iOS accepts (project.yml) and the asset sets agree.

An icon missing from project.yml fails only when somebody picks it, and one with an alpha channel renders wrongly as an
alternate icon (#708), so both are checked here from the files themselves.
"""
import json
import re
import struct
import unittest
from pathlib import Path

ROOT = Path(__file__).resolve().parent.parent
ASSETS = ROOT / "StrandiOS/Resources/Assets.xcassets"
PICKER = (ROOT / "Strand/Screens/SettingsPreviews.swift").read_text(encoding="utf-8")


def offered() -> set[str]:
    return set(re.findall(r'return "(AppIcon-[A-Za-z]+)"', PICKER))


def png_header(path: Path) -> tuple[int, int, int]:
    """(width, height, colour type) of a PNG; colour types 4 and 6 carry alpha."""
    head = path.read_bytes()[:26]
    width, height = struct.unpack(">II", head[16:24])
    return width, height, head[25]


class AppIconTests(unittest.TestCase):
    def test_every_offered_icon_is_declared_and_has_its_pictures(self):
        self.assertGreaterEqual(len(offered()), 3)
        declared = set(re.findall(r"^ {12}(AppIcon-[A-Za-z]+):$", (ROOT / "project.yml").read_text(encoding="utf-8"), re.M))
        self.assertEqual(offered(), declared)
        self.assertEqual(offered(), {p.stem for p in ASSETS.glob("AppIcon-*.appiconset")})

    def test_icons_are_full_size_and_opaque(self):
        for folder in ASSETS.glob("AppIcon*.appiconset"):
            for entry in json.loads((folder / "Contents.json").read_text(encoding="utf-8"))["images"]:
                with self.subTest(icon=folder.stem, file=entry["filename"]):
                    width, height, colour = png_header(folder / entry["filename"])
                    self.assertEqual((width, height), (1024, 1024))
                    self.assertNotIn(colour, (4, 6), "an app icon must not have an alpha channel")

    def test_every_preview_exists(self):
        previews = re.findall(r'return "(icon-preview-[a-z]+)"', PICKER)
        self.assertEqual(len(previews), len(offered()) + 1)
        for name in previews:
            contents = json.loads((ASSETS / f"{name}.imageset/Contents.json").read_text(encoding="utf-8"))
            for entry in contents["images"]:
                self.assertTrue((ASSETS / f"{name}.imageset" / entry["filename"]).is_file(), f"{name}: {entry['filename']}")

    def test_white_stays_white_in_the_dark(self):
        folder = ASSETS / "AppIcon-White.appiconset"
        self.assertEqual((folder / "icon_1024.png").read_bytes(), (folder / "icon_1024_dark.png").read_bytes())


if __name__ == "__main__":
    unittest.main()
