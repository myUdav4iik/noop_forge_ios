# Theme review across the iPhone tabs (plan 10a, item 1)

Captured 2026-12-17 on the iPhone 18 Pro simulator with demo data, English, by
`Tools/screens/run_ios.sh --run theme-20261217` (screenshots in `artifacts/screens/theme-20261217/ios/en`, not
committed). Light: 13 of the 38 core pages before the simulator died (every tab root, You, the Settings hub,
Profile, Alerts and reminders, How NOOP scores, the strap page, Today & Trends, a training page). Dark: the tab
roots and the Settings hub. Not captured: the other 25 core pages, the 101 extended pages, You in dark, and the
Nutrition tab itself (its first-run setup sheet covers it in the demo).

Dark showed no defect of its own on the pages captured; every item below holds in both themes. Each item names
what differs and a proposed rule. The rules are proposals for the owner to confirm before the per-tab fixes.

## Headers and actions

1. **Two header forms.** Today leads with the date in proportional type with a chevron; Training, Sleep and
   Health show a large title with the date under it in mono. Rule: one date style everywhere (proposed: Today's,
   since the date opens the timeline there), with the title kept on the other tabs.
2. **Four different action rows.** Today: strap, bell, add, settings (no search). Training: strap, search,
   customize, settings. Sleep and Health: strap, search, settings. Rule: the same set in the same order on every
   tab (strap, search, the tab's one action, settings); the bell joins only where alerts live.
3. **Three button treatments in one row.** Today's add is a filled blue circle, Training's customize a filled
   grey circle, the rest plain glyphs. Rule: plain glyphs; one filled button at most, in the section accent.
4. **Customize lives in two places.** Today puts it under the dials beside "Active"; Training in the header.
   Rule: one place on every tab that has a board.
5. **Only Today pins anything on scroll** (the score strip). Other tabs let the header scroll away. Fine as is if
   intended; otherwise give every tab the same pinned date and actions.

## Section art

6. **Training's scene reads as two stamps.** Two separate orange ASCII rings float above Start training, where
   Today, Sleep and Health each have one full-width band (horizon, night sky, pulse). Rule: one full-width band
   per tab root; Training's contour drawn as a band.
7. **Nutrition** shows no scene by design (food photography), but its tab root needs a capture past the setup
   sheet before it can be compared.

## Section titles and links

8. **Three title forms.** A single bold title (Training "Your plans", "Muscles"; Sleep "Stages in lanes"), a
   caption over a headline sentence (Health "Your vitals" / "4 of 5 in your usual range"), and Today's board
   with no section titles. Rule: `ForgeSectionTitle` for every section; a sentence that reports something goes
   inside a card.
9. **One role, three looks for a title's link.** Training "Week" (orange text), Today "Show all" (blue text),
   Health "Edit" (green pill). Rule: plain text in the section accent.

## Accent colour

10. **System blue as a stray accent.** Today's add and "Show all", the filled blue close on the You sheet,
    Profile's "Edit", and How NOOP scores' "Got it" are system blue, which is no section's accent. Rule: Today and
    the shared pages use one named neutral accent from `ForgeColor`; sections use their own.
11. **Segmented controls.** Training, Muscles and How NOOP scores use a white pill on grey; Profile's sex picker
    fills its selection pink. Rule: one segmented style.

## Repeated hint

12. **"Hold any card to move or hide it"** appears as its own card on Training, Sleep and Health, high on each
    page. Rule: show it once, on the first board the wearer opens, and dismiss it everywhere at once.

## Type

13. **Mono for links on Sleep.** "Correct sleep times" is set in mono, where links elsewhere ("Live readings",
    "New plan", "Plan and library") are proportional. Rule: mono for figures, times and dates only.

## Empty and missing states

14. **An empty chart without words.** Sleep's "Stages in lanes" heart-rate lane draws its axes and grid with no
    line and no message when the night has no heart rate, where Today's Deep Timeline says "No heart rate from
    today yet". Rule: every chart without data says so in the same words and drops the empty grid.
15. **"No Data" as a card title** on Today (before the morning's data): name what is missing instead.

## Settings and You

16. **Three title placements.** Settings pages put an inline title beside a circled back chevron; How NOOP scores
    centres its title; You is a sheet with a Settings / You switch and a filled close. Rule: inline leading titles
    on every pushed page; the sheet's close as a plain glyph.

## Next

Confirm or change the rules above, then fix tab by tab (plan 10a item 4): the shared pieces first (header and
action row, section title and link, accent, segmented style, the hint, empty chart), since one change in
`ForgeTheme` / `ForgeKit` fixes most tabs at once; then each tab's own items, with photos of every changed page in
both themes. Capture the remaining core pages in the same run before calling the review complete.
