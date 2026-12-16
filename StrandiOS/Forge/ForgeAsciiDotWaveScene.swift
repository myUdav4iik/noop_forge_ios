#if os(iOS)
import SwiftUI

/// A halftone sky set in type: a staggered lattice of dot characters whose size is the local value of a slowly
/// moving field. Three low, interfering waves roll across a gradient that is strongest at the top of the screen
/// and gone by its lower third, and a few soft open clouds drift through it, so the dots swell from "·" to "⬤"
/// and shrink back in travelling bands. Nothing slides: each dot stays in its place and only changes size.
///
/// The lower part of the screen stays empty because the cards with numbers sit there.
enum ForgeAsciiDotWaveScene: ForgeAsciiAnimation {
    static let stillTime: Double = 46
    static let framesPerSecond: Double = 8

    /// Dot glyphs from smallest to largest, all centred on the line so a growing dot does not jump.
    private static let ramp: [Character] = ["·", "⦁", "•", "●", "⬤"]

    /// A plane wave over the frame, in widths: the field's slow swell.
    private struct Wave {
        /// Direction of travel, in radians.
        let angle: Double
        /// Wavelength, in frame widths.
        let length: Double
        /// Seconds for a crest to travel one wavelength.
        let period: Double
        let weight: Double
    }

    /// Long, slow waves at different angles; their interference makes the bands break and re-form.
    private static let waves: [Wave] = [
        Wave(angle: 0.35, length: 0.95, period: 26, weight: 0.50),
        Wave(angle: 2.60, length: 0.70, period: 21, weight: 0.32),
        Wave(angle: 1.45, length: 1.60, period: 41, weight: 0.30),
    ]

    /// One open cloud: a few overlapping puffs that drift together and wrap round the frame's width.
    private struct Cloud {
        /// Horizontal position at time zero, in widths.
        let x: Double
        /// Height of the cloud's centre, in heights (0 the top of the frame).
        let y: Double
        /// Drift, in widths per second.
        let speed: Double
        /// Puffs as offsets from the centre and radii, all in widths.
        let puffs: [(dx: Double, dy: Double, r: Double)]
    }

    private static let clouds: [Cloud] = [
        Cloud(x: 0.15, y: 0.17, speed: 0.0065,
              puffs: [(-0.10, 0.03, 0.10), (0.0, -0.02, 0.14), (0.11, 0.02, 0.11), (0.03, 0.06, 0.09)]),
        Cloud(x: 0.70, y: 0.36, speed: 0.0045,
              puffs: [(-0.09, 0.02, 0.09), (0.02, -0.01, 0.12), (0.12, 0.03, 0.08)]),
        Cloud(x: 1.25, y: 0.06, speed: 0.0085,
              puffs: [(-0.06, 0.0, 0.08), (0.04, -0.02, 0.10), (0.12, 0.01, 0.07)]),
    ]

    /// The widest a cloud reaches from its centre, in widths: how far off-frame it travels before wrapping.
    private static let cloudReach = 0.30

    static func draw(in context: inout GraphicsContext, size: CGSize, time: Double, palette: ForgeAsciiPalette) {
        guard size.width > 1, size.height > 1 else { return }
        // Smaller type in a small preview so the lattice still shows a field rather than a handful of dots, and
        // larger type on a large frame (an iPad) so the lattice stays near 2,500 places and the glyph budget holds.
        let fontSize = max(min(max(size.width / 40, 7), 10), (size.width * size.height / 3_600).squareRoot())
        let grid = ForgeAsciiGrid(size: size, fontSize: fontSize)
        guard grid.cols > 0, grid.rows > 0 else { return }
        var glyphs = ForgeAsciiGlyphs(fontSize: fontSize, weight: .semibold)

        let width = Double(size.width), height = Double(size.height)
        let centres = cloudCentres(time: time)
        // The gradient is gone by this fraction of the height; rows below it are never visited. A tall frame keeps
        // its lower third empty for the cards; a short, wide one (a preview) lets the field reach further down.
        let fadeEnd = height > width ? 0.68 : 0.95
        let lastRow = min(grid.rows - 1, Int(fadeEnd * height / Double(grid.cell.height)) + 1)
        guard lastRow >= 0 else { return }
        let quieter = palette.dark ? 0.0 : 0.05

        for row in 0...lastRow {
            // A staggered lattice: each row uses every other column, and alternate rows start one column in, so
            // the dots sit on a near-hexagonal grid like printed halftone.
            for col in stride(from: row % 2, to: grid.cols, by: 2) {
                let point = grid.point(col: col, row: row)

                let y = Double(point.y) / height
                let sky = skyStrength(y: y, fadeEnd: fadeEnd)
                guard sky > 0.001 else { continue }

                let x = Double(point.x) / width
                let yInWidths = Double(point.y) / width
                let cloud = cloudCover(x: x, y: yInWidths, centres: centres, height: height / width)
                let value = sky * (0.42 + 0.72 * swell(x: x, y: yInWidths, time: time)) * (1 - 0.97 * cloud)

                // A fixed per-dot jitter softens the edges between sizes into a dither rather than hard rings.
                let grain = forgeAsciiHash(col, row, 7)
                let level = Int(((value + (grain - 0.5) * 0.14) * Double(ramp.count + 1)).rounded(.down))

                if level <= 0 {
                    // Inside a cloud, a sparse white grain keeps its outline against the empty page.
                    if cloud > 0.6, sky > 0.25, grain < 0.22 {
                        glyphs.draw("·", color: palette.ink, opacity: 0.35 + quieter, at: point, in: &context)
                    }
                    continue
                }
                let step = min(level, ramp.count) - 1
                // The very largest dots turn white here and there, so the sky reads blue and white.
                let isWhite = step == ramp.count - 1 && grain > 0.5
                let color = isWhite ? palette.ink : palette.accent
                let opacity = (isWhite ? 0.9 : 0.5 + 0.14 * Double(step)) + quieter
                glyphs.draw(ramp[step], color: color, opacity: min(opacity, 1), at: point, in: &context)
            }
        }
    }

    /// How strong the halftone is at a height (0 the top): full at the top, easing to nothing at `fadeEnd`.
    private static func skyStrength(y: Double, fadeEnd: Double) -> Double {
        let t = min(max(y / fadeEnd, 0), 1)
        let eased = 1 - t * t * (3 - 2 * t)
        return eased * (0.55 + 0.45 * eased)
    }

    /// The waves' combined value at a point, 0…1. `x` and `y` are in frame widths.
    private static func swell(x: Double, y: Double, time: Double) -> Double {
        var sum = 0.0, total = 0.0
        for wave in waves {
            let along = x * cos(wave.angle) + y * sin(wave.angle)
            sum += wave.weight * sin(2 * .pi * (along / wave.length - time / wave.period))
            total += wave.weight
        }
        return 0.5 + 0.5 * sum / total
    }

    /// Each cloud's centre at `time`, in widths, wrapping round so a cloud leaves on the right and returns on
    /// the left. Computed once per frame.
    private static func cloudCentres(time: Double) -> [Double] {
        let span = 1 + 2 * cloudReach
        return clouds.map { cloud in
            let travelled = (cloud.x + cloudReach + cloud.speed * time).truncatingRemainder(dividingBy: span)
            return (travelled < 0 ? travelled + span : travelled) - cloudReach
        }
    }

    /// How much cloud covers a point, 0 open sky to 1 a cloud's heart, with a soft edge. `x` and `y` are in
    /// widths; `height` is the frame's height in widths, to place the clouds.
    private static func cloudCover(x: Double, y: Double, centres: [Double], height: Double) -> Double {
        var cover = 0.0
        for (cloud, centre) in zip(clouds, centres) {
            let cy = cloud.y * height
            for puff in cloud.puffs {
                let dx = x - (centre + puff.dx), dy = y - (cy + puff.dy)
                let reach = puff.r * 1.25
                guard abs(dx) < reach, abs(dy) < reach else { continue }
                let distance = (dx * dx + dy * dy).squareRoot() / puff.r
                // Solid inside 0.65 of the radius, fading out to 1.25 of it.
                let t = min(max((1.25 - distance) / 0.6, 0), 1)
                cover = max(cover, t * t * (3 - 2 * t))
            }
        }
        return cover
    }
}
#endif
