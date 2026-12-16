# NOOP Forge · ASCII Horizon

Design for a glance at a phone. **Let the reading be the first thing people understand and the artwork be what they remember.** Give the screen one strong focal point, a quiet background and a clear next action.

<picture>
  <source media="(prefers-color-scheme: dark)" srcset="StrandiOS/Resources/Assets.xcassets/AsciiHorizon.imageset/dusk.png">
  <img src="StrandiOS/Resources/Assets.xcassets/AsciiHorizon.imageset/dawn.png" alt="An orange sun setting between blue and violet mountains, drawn with tiny characters above a mint foreground.">
</picture>

The default iPhone look pairs **Colorful** with **ASCII** score rings, a plain canvas and 78% card opacity. Keep the wearer’s saved theme, photo, sky, score style and layout choices. Treat this guide as the visual direction for new work. Preserve existing actions, navigation, calculations and data sources.

## What to borrow from the references

| Reference | Detail to carry forward | Application |
| --- | --- | --- |
| [ASCII eye](https://i.pinimg.com/736x/6f/d7/d4/6fd7d44cb1f7292ff28bb7134ab944d7.jpg) | The image reads at a distance. Individual characters appear up close. | Build the silhouette first, then model light with glyph density. Keep UI text crisp and separate. |
| [Halftone hand](https://i.pinimg.com/736x/cc/d4/35/ccd435211b4466ac3575571f2726166b.jpg) | Specks disperse into empty space at the edges of a bright subject. | Give the sun a dense core. Let isolated marks trail into the sky and taper away above the dials. |
| [Market dashboard](https://i.pinimg.com/1200x/38/31/60/383160f09a1e110876b8bab311ef811d.jpg) | Fine divisions, measured intervals and small charts line up across panels. | Use evenly spaced ticks, stable digits and aligned sparklines. Move detailed chart controls into the drill-down. |
| [Modular dashboard](https://i.pinimg.com/1200x/d5/a1/82/d5a182703ee1b3a1ea382ee5c80a059f.jpg) | A few large figures organize a field of smaller ones. Muted blue interrupts graphite. | Give one group the full width. Use smaller, equal tiles below it. Put richer color in the art, chart strokes and actions. |

Use Apple’s [layout](https://developer.apple.com/design/human-interface-guidelines/layout), [typography](https://developer.apple.com/design/human-interface-guidelines/typography) and [motion](https://developer.apple.com/design/human-interface-guidelines/motion) guidance for the parts people touch and read. Keep native navigation, sheets, gestures and focus behavior.

## Compose the screen

The Today screen below shows the reading order. Values are illustrative. Use the app’s localized score names and the wearer’s units.

```text
Today                             Alerts   +   Settings
Mon, Dec 14  ⌄

        .     ·          .---.           +      .
       /#\       .     .+@@@@@+.       /##\
  .  /#++#\__/\      :#@@@@@@@#:  /\_/##++\    .
  /\/+=::==+#++\___/\_+#%%%#+_ /++#==::=+\__/\
  ..    . .  .   .  .  .    .    .  ..     .   .

         22                67                91
      Recovery           Strain            Sleep

Active                                      Customize

You slept 7 h 15 min last night.
How did you sleep?

HRV                 Rest HR             Steps
47 ms               55 bpm              7,385
```

- **Header** — Group the date with the title. On Today, tapping the heading opens the timeline when enabled. Use plain symbols for secondary actions, a dot for unread updates and one filled button for Add entry. The gear opens Settings, with You beside it.
- **Focal point** — Today gets one illustrated card with three equally weighted dials. On Sleep, lead with duration and the overnight chart. On Training, lead with the start action. Leave artwork off routine forms and dense detail screens.
- **Explanation** — Follow the numbers with one short observation and one useful action. Use sentence case. Keep units beside values and make missing data explicit.
- **Details** — Align tile titles, figures and chart baselines. Show the metric, its unit, a meaningful change and a small trend. Keep deeper comparisons behind a tap. Pair the status control with **Customize** below the rings. A long press on a tile opens the same editor.
- **Editing** — Keep Cancel, Add a widget and Done visible while arranging. Give controls room above each tile. Use the menu for narrow widths and keep drag actions available as menu commands. Search covers both Metrics and Cards.
- **Scrolling** — Once the dials leave the viewport, show their values in one inset, backed capsule. Tap it to return to the dials. Hide it while editing. Keep the final action fully reachable above the tab bar.

## Color and materials

Use these as reference swatches for the Colorful profile. In code, read the semantic tokens. Eight-digit hex values include alpha in the last pair.

| Role | Light | Dark | Swift token |
| --- | --- | --- | --- |
| Canvas | `#F1F3F6` | `#0D0E12` | `ForgeColor.canvas` |
| Card | `#FFFFFF` | `#1C1E25` | `ForgeColor.card` |
| Inset control | `#E6EAF0` | `#282B34` | `ForgeColor.raised` |
| Primary text and digits | `#000000` | `#FFFFFF` | `ForgeColor.text` |
| Secondary text | `#3C3C43D8` | `#EBEBF5B8` | `ForgeColor.secondary` |
| Border before opacity | `#AEAEB2` | `#636366` | `NoopVisualStyle.border` |
| Strain dial | `#FF8A1F` | `#FF9F36` | `StrandPalette.organicEffort` |
| Sleep dial | `#7265FF` | `#8B80FF` | `StrandPalette.organicRest` |
| Missing score | `#AAB2C0` | `#8A94A4` | `StrandPalette.organicMissing` |

Recovery follows the actual score through `StrandPalette.chargeRingColor(_:)`. Keep the number neutral and the arc colored. Use `ForgeColor.accent` for the main action. Pair every meaningful color with a label, value, shape or direction.

Use a 1 pt inside stroke at 32% of the card’s effective opacity. Increase Contrast brings the stroke up to the card’s opacity. Reduce Transparency makes the card solid. Reserve glass for floating controls and navigation. Leave ordinary tiles flat, with no cast shadow or luminous rim.

## Type and spacing

Use the system sans serif for sentences and the system monospaced face for readings, dates and short dial labels. Keep digits stable while values change. Use SF Symbols for controls. Leave illustration glyphs out of functional text.

| Element | Treatment |
| --- | --- |
| Screen title | `ForgeFont.headerTitle` · title, bold |
| Section heading | `ForgeFont.section` · title 3, semibold |
| Card title and body | `ForgeFont.cardTitle` · headline, then `ForgeFont.body` · subheadline |
| Date and dial labels | `ForgeFont.metadata` · mono footnote, `ForgeFont.dialLabel` · mono caption |
| Metric and dial figures | `StrandFont.number` and `StrandFont.dial` · mono, regular or medium |

Use `NoopMetrics` and `ForgeRadius`. Measurements are in points.

| Placement | Measure |
| --- | --- |
| Related detail, icon to label, adjacent tiles | 4 / 8 / 12 |
| Page margins and standard card padding | 16 |
| Gap between major sections | 24 |
| Inner control, card and illustrated card radii | 8 / 12 / 20 |
| Header control | 36 visible inside a 44 × 44 target |
| Standard action row | 48 minimum height |

At larger text sizes, move changes below the value, stack the pinned figures above their labels and let the header take another row. At accessibility sizes, use at most two tile columns and drop decorative dial chevrons. Keep the battery symbol inside its circle. Never truncate a reading or split a short label like “Recovery” mid-word.

## Draw the signature

**Artwork.** Start with a wide, shallow silhouette. The [day](StrandiOS/Resources/Assets.xcassets/AsciiHorizon.imageset/dawn.png) and [night](StrandiOS/Resources/Assets.xcassets/AsciiHorizon.imageset/dusk.png) originals use 160 columns × 33 rows of 7 × 9 pixel cells, exported at 1120 × 297 px. A useful density progression is `. : - = + * # 0 8 @`. Leave real gaps between clusters.

Layer a warm apricot sun behind cool violet ridges, blue peaks and a mint foreground. Deepen the teal and indigo on paper. Lift the peaks toward icy blue on graphite. Preserve the aspect ratio and transparent edges. Keep the illustration decorative, hidden from VoiceOver and outside hit testing. It never indicates a health state.

**Dials.** For a dial frame of diameter `D`, draw a circle of diameter `0.72D` with a stroke of `0.064D`. Divide its circumference into 60 equal intervals, each 65% ink and 35% gap. Start at twelve o’clock and fill clockwise. Use secondary text at 24% opacity for the track and `0.27D` for the centered figure.

Use the existing normalized fraction for the sweep and the existing formatter for the displayed score. Allow a partial final tick. A missing reading shows an empty track and “–”. A measured zero shows “0”. Give the whole cell one accessible name, value and action.

## Motion

Let the landscape and dials arrive together. Keep the figures legible immediately and the tap targets stationary.

| Trigger | Response |
| --- | --- |
| Landscape enters | Fade in and rise 12 pt once, easing out over 720 ms. |
| Score appears or changes | Sweep to the measured fraction over 680 ms, easing out. Keep previews still. |
| Card press | Scale to 97.7% and dim to 82%. Use a spring with 0.26 s response and 0.82 damping fraction. |
| Arrange sections | Give rows a single alternating ±0.8° tilt that settles to zero with `NoopMotion.card`. |

Use `NoopMotionState.poseStill` for Reduce Motion, Low Power Mode and the app’s quiet-motion preference. In the still state, show the final art and score immediately. Retain the press dimming. Avoid looping artwork, continuously moving numbers and staggered entrances across the grid.

## Review a new screen

- [ ] One reading or action leads. A second glance reveals the supporting detail.
- [ ] Light and dark themes both preserve the silhouette, chart lines and secondary text.
- [ ] A narrow iPhone, large text and long translated labels leave values, units and actions readable.
- [ ] Empty, zero, loading and populated states are distinguishable. Both score scales use the app’s formatter.
- [ ] VoiceOver reads the metric and value once. Reduce Motion and Reduce Transparency preserve every action.
- [ ] Scroll to both ends. Check the pinned bar, tab bar, editor and sheets for obscured controls.
- [ ] Existing settings, gestures and routes still work. Compare screenshots with the same data in both themes.

## Implementation references

Start with [ForgeTheme](StrandiOS/Forge/ForgeTheme.swift), [shared colors](Packages/StrandDesign/Sources/StrandDesign/NoopVisualStyle.swift), [metrics](Packages/StrandDesign/Sources/StrandDesign/Components.swift) and [typography](Packages/StrandDesign/Sources/StrandDesign/Typography.swift). See [Today](StrandiOS/Forge/ForgeTodayView.swift), [score rings](Strand/Liquid/ScoreRing.swift), [motion preferences](Packages/StrandDesign/Sources/StrandDesign/NoopMotion.swift) and [appearance presets](Strand/Forge/ForgeLook.swift) for working examples.
