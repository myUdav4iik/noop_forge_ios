#!/usr/bin/env python3
"""Pins Tools/local_tests_select.py: changed paths in, local test legs out.

The selection decides what `Tools/local-tests.sh` runs and what `.githooks/pre-push` requires, so a wrong
answer here is a push that went out with a suite unrun. The cases are the gaps of I18N_CI_PLAN §4.2:
dependents of a changed package (T5), a package that links app files (T1) and the iOS tests' own folder (T4).
"""

from __future__ import annotations

import subprocess
import sys
import unittest
from pathlib import Path

import ci_workflows as cw
import local_tests_select as lts

ROOT = Path(__file__).resolve().parent.parent


def facts() -> lts.RepoFacts:
    P = lts.PackageInfo
    packages = {
        "Packages/WhoopProtocol": P("Packages/WhoopProtocol", set(), True),
        "Packages/WhoopStore": P("Packages/WhoopStore", {"Packages/WhoopProtocol"}, True,
                                 test_reads={"Tools/parity_cases/schema_oracle.json"}),
        "Packages/StrandAnalytics": P("Packages/StrandAnalytics",
                                      {"Packages/WhoopProtocol", "Packages/WhoopStore"}, True),
        "Packages/StrandDesign": P("Packages/StrandDesign", set(), True),
        # Not compiled into the apps, and it links files from elsewhere (as the Android core once did).
        "Packages/Linked": P("Packages/Linked", {"Packages/StrandAnalytics"}, True,
                             linked={"Strand/AI/CoachPersona.swift", "StrandTests/GoalTests.swift",
                                     "Packages/StrandDesign/Sources/StrandDesign/ChargeBand.swift"}),
        "Tools/SleepBench": P("Tools/SleepBench", {"Packages/StrandAnalytics"}, True),
        "Tools/EnergyBench": P("Tools/EnergyBench", {"Packages/StrandAnalytics"}, False),
    }
    return lts.RepoFacts(
        packages=packages,
        app_packages={"Packages/WhoopProtocol", "Packages/WhoopStore", "Packages/StrandAnalytics",
                      "Packages/StrandDesign"},
        app_paths=["Strand/**", "StrandTests/**", "StrandiOS/**", "NOOPWatch/**", "Packages/**", "project.yml",
                   *lts.APP_EXTRA_PATHS])


class SelectionTests(unittest.TestCase):
    def legs(self, *changed: str) -> list[str]:
        return lts.select(list(changed), facts()).legs()

    def test_docs_select_nothing(self):
        self.assertEqual(self.legs("docs/x.md", "README.md"), [])

    def test_a_package_brings_every_dependent_in_dependency_order(self):
        self.assertEqual(self.legs("Packages/WhoopProtocol/Sources/WhoopProtocol/Frame.swift"),
                         ["pkg:Packages/WhoopProtocol", "pkg:Packages/WhoopStore", "pkg:Packages/StrandAnalytics",
                          "pkg:Packages/Linked", "pkg:Tools/SleepBench", "app"])

    def test_a_package_without_tests_is_not_run(self):
        self.assertNotIn("pkg:Tools/EnergyBench", self.legs("Packages/StrandAnalytics/Sources/X.swift"))

    def test_a_linked_app_file_runs_the_package_that_links_it(self):
        self.assertEqual(self.legs("Strand/AI/CoachPersona.swift"), ["pkg:Packages/Linked", "app"])

    def test_an_unlinked_app_file_does_not(self):
        self.assertEqual(self.legs("Strand/Screens/Today.swift"), ["app"])

    def test_a_linked_strand_test_runs_the_package_and_the_app(self):
        self.assertEqual(self.legs("StrandTests/GoalTests.swift"), ["pkg:Packages/Linked", "app"])

    def test_a_link_into_another_package_counts(self):
        self.assertEqual(self.legs("Packages/StrandDesign/Sources/StrandDesign/ChargeBand.swift"),
                         ["pkg:Packages/StrandDesign", "pkg:Packages/Linked", "app"])

    def test_a_package_outside_the_apps_does_not_run_the_apple_apps(self):
        self.assertEqual(self.legs("Packages/Linked/Sources/Linked/Bridge.swift"), ["pkg:Packages/Linked"])

    def test_a_file_a_package_test_reads_runs_that_package(self):
        self.assertEqual(self.legs("Tools/parity_cases/schema_oracle.json"),
                         ["pkg:Packages/WhoopStore", "pkg:Packages/StrandAnalytics", "pkg:Packages/Linked",
                          "pkg:Tools/SleepBench"])

    def test_ios_tests_run_the_app_leg(self):
        self.assertEqual(self.legs("StrandiOSTests/WeightWriteBackGuardTests.swift"), ["app"])

    def test_reasons_name_the_cause(self):
        sel = lts.select(["Packages/WhoopProtocol/Sources/X.swift"], facts())
        self.assertEqual(sel.reasons["pkg:Packages/WhoopStore"], "depends on WhoopProtocol")
        self.assertTrue(sel.reasons["pkg:Packages/WhoopProtocol"].startswith("changed: "))


class RepositoryFactsTests(unittest.TestCase):
    """The real tree, read from HEAD: the facts the selection rests on must still hold."""

    @classmethod
    def setUpClass(cls):
        cls.facts = lts.load_facts(cw.GitTree(ROOT, "HEAD"))

    def test_app_paths_come_from_app_build_yml(self):
        app = cw.load_workflow(cw.GitTree(ROOT, "HEAD"), "app-build.yml")
        self.assertEqual(self.facts.app_paths, app.paths_for("pull_request", "push") + lts.APP_EXTRA_PATHS)
        self.assertIn("Strand/**", self.facts.app_paths)

    def test_a_whoopstore_change_reaches_its_dependents(self):
        sel = lts.select(["Packages/WhoopStore/Sources/WhoopStore/Database.swift"], self.facts)
        self.assertIn("Packages/StrandAnalytics", sel.packages)
        self.assertLess(sel.packages.index("Packages/WhoopStore"), sel.packages.index("Packages/StrandAnalytics"))
        self.assertTrue(sel.app)

    def test_the_universe_covers_every_package_with_tests(self):
        uni = lts.universe(self.facts)
        self.assertIn("Packages/StrandAnalytics", uni)
        self.assertIn("Tools/SleepPSG", uni)
        self.assertNotIn("Tools/Backfill", uni)

    def test_cli_shell_output_is_evaluable(self):
        out = subprocess.run([sys.executable, str(ROOT / "Tools/local_tests_select.py"), "--base", "HEAD",
                              "--head", "HEAD", "--format", "shell"], cwd=ROOT, check=True,
                             capture_output=True, text=True).stdout
        self.assertEqual(out, "APP=0\nPACKAGES=()\n")


if __name__ == "__main__":
    unittest.main()
