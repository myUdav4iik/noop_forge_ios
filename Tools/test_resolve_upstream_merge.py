#!/usr/bin/env python3
"""Pins `resolve-upstream-merge.py`: which paths an upstream merge must lose again, and which conflicts it
leaves for a person."""
import importlib.util
import pathlib
import unittest

ROOT = pathlib.Path(__file__).resolve().parent.parent
_spec = importlib.util.spec_from_file_location("rum", ROOT / "Tools/resolve-upstream-merge.py")
rum = importlib.util.module_from_spec(_spec)
_spec.loader.exec_module(rum)

ENTRIES = ["android/", ".github/workflows/android.yml"]


class ResolveUpstreamMergeTests(unittest.TestCase):

    def test_a_listed_file_and_everything_under_a_listed_directory_count(self):
        self.assertTrue(rum.is_removed("android/app/build.gradle.kts", ENTRIES))
        self.assertTrue(rum.is_removed(".github/workflows/android.yml", ENTRIES))
        self.assertFalse(rum.is_removed(".github/workflows/android.yml.bak", ENTRIES))
        self.assertFalse(rum.is_removed("androidx/A.kt", ENTRIES))

    def test_a_file_upstream_added_under_a_removed_directory_is_removed_although_it_merged_cleanly(self):
        remove, by_hand = rum.plan(index_paths={"android/app/src/New.kt"}, unmerged=set(), entries=ENTRIES)
        self.assertEqual(["android/app/src/New.kt"], remove)
        self.assertEqual([], by_hand)

    def test_a_delete_modify_conflict_on_a_listed_path_is_ours_and_others_are_left_by_hand(self):
        remove, by_hand = rum.plan(
            index_paths=set(),
            unmerged={"android/app/build.gradle.kts", ".github/workflows/android.yml", "Strand/App/AppModel.swift"},
            entries=ENTRIES)
        self.assertEqual([".github/workflows/android.yml", "android/app/build.gradle.kts"], remove)
        self.assertEqual(["Strand/App/AppModel.swift"], by_hand)

    def test_comments_and_blank_lines_are_ignored_and_paths_leaving_the_repository_are_refused(self):
        self.assertEqual(["android/"], rum.read_entries("# note\n\nandroid/\n"))
        for bad in ("/etc/passwd", "../outside", "a/../../b"):
            with self.subTest(bad=bad), self.assertRaises(ValueError):
                rum.read_entries(bad + "\n")

    def test_the_shipped_list_parses_and_names_only_paths_absent_from_the_tree(self):
        """A listed path still present would mean the removal it records never landed."""
        entries = rum.read_entries((ROOT / "Tools/fork_removed_paths.txt").read_text(encoding="utf-8"))
        self.assertIn("android/", entries)
        for entry in entries:
            self.assertFalse((ROOT / entry).exists(), f"{entry} is listed as removed but exists in the tree")


if __name__ == "__main__":
    unittest.main()
