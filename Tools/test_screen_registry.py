"""docs/fork/pages.json against the start-route tables of the iOS app.

Every launch item the tables resolve (--demo-tab / --demo-route / --demo-screen in RootTabView.swift and
StrandiOSApp.swift) belongs to exactly one page, a declared prefix family or the not_pages list; every item the
registry names opens something. A route added without a registry entry fails here, and so does an entry whose
route was renamed, instead of a capture that photographs the wrong page.
"""
import json
import unittest

from screens import registry, routes


class RouteParserFloorTests(unittest.TestCase):
    """A table that changed shape parses to few items rather than failing; these floors make that loud."""

    def test_ios_tables_parse(self):
        items = routes.ios_items()
        self.assertGreaterEqual(sum(k.startswith("tab:") for k in items), 7)
        self.assertGreaterEqual(sum(k.startswith("route:") for k in items), 200)
        self.assertGreaterEqual(sum(k.startswith("screen:") for k in items), 40)
        self.assertEqual(items["route:settings"], "ForgeYouView")
        self.assertEqual(items["route:settings-hub"], "ForgeYouRoute.settings")
        self.assertEqual(items["route:goals"], "TabRoute.goals")
        self.assertEqual(items["route:page-languageunits"], "SettingsPage.languageUnits")


class RegistryTests(unittest.TestCase):
    def setUp(self):
        self.reg = registry.load()

    def test_registry_is_sound(self):
        self.assertEqual(registry.validate(self.reg), [])

    def test_every_ios_item_is_registered(self):
        self.assertEqual(registry.unregistered(self.reg, "ios", routes.ios_items()), [],
                         "iOS start routes without a page in docs/fork/pages.json (python3 -m screens.registry --suggest)")

    def test_core_tier_stays_a_size_a_run_can_take(self):
        # The core tier runs in every language; about 40 pages is what the plan budgets.
        core = [p for p in self.reg["pages"] if p["tier"] == "core"]
        self.assertGreaterEqual(len(core), 25)
        self.assertLessEqual(len(core), 60)

    def test_tabs_are_registered_by_their_tab_id(self):
        ids = registry.by_id(self.reg)
        for tab in ("today", "health", "training", "sleep", "nutrition"):
            self.assertEqual(ids[f"tab:{tab}"]["ios"]["launch"], f"tab:{tab}")

    def test_no_page_carries_another_platform(self):
        self.assertEqual([p["id"] for p in self.reg["pages"] if set(p) & {"android"}], [])

    def test_launch_arguments(self):
        page = registry.by_id(self.reg)["forgecycle"]
        self.assertEqual(registry.ios_launch_args(page, self.reg),
                         ["--demo-data", "--demo-cycle", "--demo-route", "forgecycle"])

    def test_the_settings_name_opens_you(self):
        ids = registry.by_id(self.reg)
        self.assertIn("route:settings", registry.items_of(ids["you"], "ios"))

    def test_dedupe_by_destination_keeps_the_first(self):
        pages = [{"id": "a", "ios": {"launch": "route:x"}}, {"id": "b", "ios": {"launch": "route:y"}},
                 {"id": "c", "ios": {"launch": "route:z"}}]
        keep, same = registry.dedupe_by_destination(pages, "ios", {"route:x": "D1", "route:y": "D1", "route:z": "D2"})
        self.assertEqual([p["id"] for p in keep], ["a", "c"])
        self.assertEqual(same, {"b": "a"})

    def test_select_rejects_unknown_ids(self):
        with self.assertRaises(KeyError):
            registry.select(self.reg, "ios", ids=["no-such-page"])


class ValidateCatchesDriftTests(unittest.TestCase):
    """validate() itself, on a small synthetic registry, so a loosened check cannot pass silently."""

    def reg(self, **page):
        base = {"id": "goals", "title": "Goals", "group": None, "tier": "core", "scrolls": True,
                "ios": {"status": "opens", "launch": "route:goals"}}
        base.update(page)
        return {"pages": [base], "families": [], "not_pages": {}}

    def check(self, reg, ios=None):
        return registry.validate(reg, ios if ios is not None else {"route:goals": "G"})

    def test_clean(self):
        self.assertEqual(self.check(self.reg()), [])

    def test_route_without_entry(self):
        problems = self.check(self.reg(), ios={"route:goals": "G", "route:new": "N"})
        self.assertTrue(any("'route:new'" in p and "no registry entry" in p for p in problems), problems)

    def test_entry_without_route(self):
        problems = self.check(self.reg(), ios={})
        self.assertTrue(any("opens nothing" in p for p in problems), problems)

    def test_missing_needs_reason_and_no_launch(self):
        problems = self.check(self.reg(ios={"status": "missing"}), ios={})
        self.assertTrue(any("without a reason" in p for p in problems), problems)
        problems = self.check(self.reg(ios={"status": "missing", "reason": "x", "launch": "route:goals"}))
        self.assertTrue(any("names a launch item" in p for p in problems), problems)

    def test_a_page_that_does_not_open_is_reported(self):
        problems = self.check(self.reg(ios={"status": "n/a", "reason": "x"}), ios={})
        self.assertTrue(any("does not open on iOS" in p for p in problems), problems)

    def test_a_group_is_a_name(self):
        problems = self.check(self.reg(group=3))
        self.assertTrue(any("group must be" in p for p in problems), problems)

    def test_family_members_need_no_entry(self):
        reg = self.reg()
        reg["families"] = [{"platform": "ios", "prefix": "route:metric-", "note": "n"}]
        self.assertEqual(self.check(reg, ios={"route:goals": "G", "route:metric-hrv": "M"}), [])

    def test_item_claimed_twice(self):
        reg = self.reg()
        reg["pages"].append(dict(reg["pages"][0], id="goals2"))
        problems = self.check(reg)
        self.assertTrue(any("already claimed" in p for p in problems), problems)


class RegistryFileTests(unittest.TestCase):
    def test_json_loads_and_lists_pages_in_one_block_each(self):
        text = registry.REGISTRY.read_text(encoding="utf-8")
        data = json.loads(text)
        self.assertGreater(len(data["pages"]), 100)
        self.assertIn("_about", data)


if __name__ == "__main__":
    unittest.main()
