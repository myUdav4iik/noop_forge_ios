#if os(iOS)
import SwiftUI

/// A cloudy sky set in type, drawn behind Today. Cumulus clouds at three depths drift slowly to the right and wrap
/// around; while they drift, each puff inside a cloud breathes and wanders a little and a slow, boiling noise
/// roughens their edges, so a cell's glyph climbs and falls along the ramp ". : - = + * #" as the cloud's density
/// there rises and falls. Far clouds sit high, small and faint; near ones are larger, lower and stronger, and
/// cover the far ones where they overlap. Between them a sparse scatter of specks twinkles, and one small glint
/// of sun hides whenever a cloud passes over it.
///
/// Everything is computed from `time` alone: cloud positions, puff sizes and the noise are functions of time and
/// of fixed seeds, so the same time always draws the same frame.
enum ForgeAsciiCloudScene: ForgeAsciiAnimation {
    static let stillTime: Double = 46
    static let framesPerSecond: Double = 7

    // MARK: - The sky

    /// The density ramp, thinnest first.
    private static let ramp: [Character] = [".", ":", "-", "=", "+", "*", "#"]

    /// One depth of sky. Every cloud in a layer drifts at the layer's pace, so the noise that roughens its edges
    /// can drift with it.
    private struct Layer {
        /// Seconds for the layer to drift one screen width.
        let crossing: Double
        /// The densest ramp glyph the layer may use: far clouds stay thin.
        let densest: Int
        /// Glyph opacity on a dark page and on a light one.
        let darkOpacity: Double
        let lightOpacity: Double
        /// The size of the edge noise's cells, in screen widths.
        let grain: Double
    }

    /// Far, middle and near, in drawing order from the back.
    private static let layers: [Layer] = [
        Layer(crossing: 240, densest: 3, darkOpacity: 0.30, lightOpacity: 0.38, grain: 0.045),
        Layer(crossing: 150, densest: 4, darkOpacity: 0.46, lightOpacity: 0.55, grain: 0.06),
        Layer(crossing: 95, densest: 6, darkOpacity: 0.56, lightOpacity: 0.68, grain: 0.08),
    ]

    /// A puff of a cloud shape, in units of the cloud's width: `dx` across from its centre, `dy` down from it
    /// (negative is up), `r` its radius.
    private struct PuffShape {
        let dx: Double
        let dy: Double
        let r: Double
    }

    /// Cloud outlines: a towering cumulus, a long low bank and a small tuft. Each has a flat base at `baseLine`.
    private static let shapes: [[PuffShape]] = [
        [PuffShape(dx: -0.33, dy: 0.0, r: 0.16), PuffShape(dx: -0.16, dy: -0.12, r: 0.21),
         PuffShape(dx: 0.04, dy: -0.22, r: 0.24), PuffShape(dx: 0.22, dy: -0.10, r: 0.20),
         PuffShape(dx: 0.38, dy: 0.0, r: 0.14), PuffShape(dx: -0.02, dy: -0.02, r: 0.22)],
        [PuffShape(dx: -0.40, dy: 0.0, r: 0.12), PuffShape(dx: -0.22, dy: -0.06, r: 0.16),
         PuffShape(dx: -0.02, dy: -0.10, r: 0.18), PuffShape(dx: 0.18, dy: -0.06, r: 0.16),
         PuffShape(dx: 0.36, dy: 0.0, r: 0.12)],
        [PuffShape(dx: -0.18, dy: -0.02, r: 0.16), PuffShape(dx: 0.0, dy: -0.14, r: 0.22),
         PuffShape(dx: 0.19, dy: -0.02, r: 0.15)],
    ]

    /// Where a cloud's flat base sits below its centre, in cloud widths, and how softly it fades out there.
    private static let baseLine = 0.10
    private static let baseSoftness = 0.12

    /// How far past either screen edge a cloud travels before wrapping, in cloud widths, so it has fully left
    /// before it comes back on the other side.
    private static let wrapMargin = 0.62

    /// One cloud: its layer, its outline, where it starts along its wrapping path (0…1), its height as a fraction
    /// of the screen and its width in screen widths.
    private struct Cloud {
        let layer: Int
        let shape: Int
        let phase: Double
        let y: Double
        let width: Double
    }

    /// The clouds, placed so that coverage gathers in the upper two thirds and thins toward the bottom.
    private static let clouds: [Cloud] = [
        // Far: high, small, faint.
        Cloud(layer: 0, shape: 1, phase: 0.05, y: 0.06, width: 0.40),
        Cloud(layer: 0, shape: 2, phase: 0.36, y: 0.12, width: 0.30),
        Cloud(layer: 0, shape: 0, phase: 0.64, y: 0.08, width: 0.36),
        Cloud(layer: 0, shape: 1, phase: 0.84, y: 0.21, width: 0.38),
        Cloud(layer: 0, shape: 2, phase: 0.20, y: 0.26, width: 0.28),
        Cloud(layer: 0, shape: 0, phase: 0.52, y: 0.32, width: 0.32),
        Cloud(layer: 0, shape: 1, phase: 0.95, y: 0.38, width: 0.30),
        // Middle.
        Cloud(layer: 1, shape: 0, phase: 0.10, y: 0.20, width: 0.54),
        Cloud(layer: 1, shape: 2, phase: 0.44, y: 0.29, width: 0.42),
        Cloud(layer: 1, shape: 1, phase: 0.74, y: 0.40, width: 0.56),
        Cloud(layer: 1, shape: 0, phase: 0.28, y: 0.48, width: 0.50),
        Cloud(layer: 1, shape: 2, phase: 0.90, y: 0.13, width: 0.38),
        Cloud(layer: 1, shape: 1, phase: 0.60, y: 0.56, width: 0.46),
        // Near: low and large.
        Cloud(layer: 2, shape: 0, phase: 0.16, y: 0.44, width: 0.78),
        Cloud(layer: 2, shape: 1, phase: 0.56, y: 0.60, width: 0.84),
        Cloud(layer: 2, shape: 0, phase: 0.84, y: 0.68, width: 0.70),
        Cloud(layer: 2, shape: 2, phase: 0.38, y: 0.33, width: 0.56),
        Cloud(layer: 2, shape: 2, phase: 0.70, y: 0.24, width: 0.48),
    ]

    /// A puff placed for one frame, in points.
    private struct Puff {
        let x: Double
        let y: Double
        let r: Double
        /// The cloud's flat base and the distance over which the cloud fades out across it.
        let base: Double
        let softness: Double
        let layer: Int
    }

    // MARK: - Drawing

    static func draw(in context: inout GraphicsContext, size: CGSize, time: Double, palette: ForgeAsciiPalette) {
        guard size.width > 1, size.height > 1 else { return }
        // About 12 pt on a phone; smaller in a small preview so it still holds a few clouds.
        let fontSize = min(12, max(7, size.width / 32))
        let grid = ForgeAsciiGrid(size: size, fontSize: fontSize)
        guard grid.cols > 0, grid.rows > 0 else { return }
        var glyphs = ForgeAsciiGlyphs(fontSize: fontSize, weight: .medium)

        let width = Double(size.width), height = Double(size.height)
        let puffs = framePuffs(time: time, width: width, height: height)
        let sun = (col: Int(Double(grid.cols) * 0.82), row: max(1, Int(Double(grid.rows) * 0.06)))
        var active: [Int] = []
        active.reserveCapacity(puffs.count)

        for row in 0..<grid.rows {
            let centre = grid.point(col: 0, row: row)
            let py = Double(centre.y)
            let yFraction = py / height
            // The sky empties toward the bottom, where the page's readings are.
            let thinning = 1 - smoothstep((yFraction - 0.60) / 0.34)

            active.removeAll(keepingCapacity: true)
            for (index, puff) in puffs.enumerated()
            where py > puff.y - puff.r && py < min(puff.y + puff.r, puff.base + puff.softness) {
                active.append(index)
            }

            for col in 0..<grid.cols {
                let point = grid.point(col: col, row: row)
                let px = Double(point.x)

                // Each layer's density here, and where the cell sits inside it (top negative, base positive).
                var density = SIMD3<Double>(repeating: 0)
                var depth = SIMD3<Double>(repeating: 0)
                for index in active {
                    let puff = puffs[index]
                    let dx = px - puff.x
                    guard abs(dx) < puff.r else { continue }
                    let dy = py - puff.y
                    let q = (dx * dx + dy * dy) / (puff.r * puff.r)
                    guard q < 1 else { continue }
                    let base = smoothstep((puff.base - py) / puff.softness + 0.5)
                    let falloff = (1 - q) * (1 - q) * base
                    density[puff.layer] += falloff
                    depth[puff.layer] += falloff * dy / puff.r
                }
                density *= thinning

                if drawCloud(col: col, row: row, px: px, py: py, density: density, depth: depth, time: time,
                             width: width, palette: palette, point: point, glyphs: &glyphs, context: &context) {
                    continue
                }
                guard density.sum() < 0.03 else { continue }

                if col == sun.col, row == sun.row {
                    // The glint flickers between two shapes now and then.
                    let glint: Character = sin(time * 2 * .pi / 11) > 0.7 ? "+" : "*"
                    glyphs.draw(glint, color: palette.highlight, opacity: palette.dark ? 0.65 : 0.8, at: point,
                                in: &context)
                } else if let speck = speck(col: col, row: row, yFraction: yFraction, time: time) {
                    glyphs.draw(speck, color: palette.accent, opacity: palette.dark ? 0.32 : 0.38, at: point,
                                in: &context)
                }
            }
        }
    }

    /// Draws the nearest layer that shows a glyph in this cell, so near clouds cover far ones. Returns whether
    /// one was drawn.
    private static func drawCloud(col: Int, row: Int, px: Double, py: Double, density: SIMD3<Double>,
                                  depth: SIMD3<Double>, time: Double, width: Double, palette: ForgeAsciiPalette,
                                  point: CGPoint, glyphs: inout ForgeAsciiGlyphs,
                                  context: inout GraphicsContext) -> Bool {
        for layerIndex in stride(from: layers.count - 1, through: 0, by: -1) {
            let amount = density[layerIndex]
            guard amount > 0.05 else { continue }
            let layer = layers[layerIndex]
            // The edge noise drifts with the layer and boils slowly, so edges keep changing shape.
            let drift = time * width / layer.crossing
            let grain = layer.grain * width
            let noise = boilingNoise(x: (px - drift) / grain, y: py / grain, time: time, seed: layerIndex)
            let rough = amount * (0.55 + 0.9 * noise)
            // Lit from above: a cloud's top reads denser than its base.
            let height = depth[layerIndex] / amount
            let lit = rough * (1 - 0.35 * max(0, height)) + 0.12 * max(0, -height)
            let level = (lit - 0.16) / 1.25
            guard level > 0 else { continue }
            // Eased so the heaviest glyphs stay in the very hearts of the clouds.
            let index = min(layer.densest, Int(pow(min(level, 1), 1.3) * Double(layer.densest + 1)))
            let core = level > 0.38
            let strength = palette.dark ? layer.darkOpacity : layer.lightOpacity
            glyphs.draw(ramp[index], color: core ? palette.ink : palette.accent,
                        opacity: strength * (0.6 + 0.4 * min(level, 1)), at: point, in: &context)
            return true
        }
        return false
    }

    /// Places every puff for this frame: each cloud at its point along its wrapping path, each puff breathing
    /// and wandering on its own slow period.
    private static func framePuffs(time: Double, width: Double, height: Double) -> [Puff] {
        var puffs: [Puff] = []
        puffs.reserveCapacity(64)
        for (cloudIndex, cloud) in clouds.enumerated() {
            let layer = layers[cloud.layer]
            let margin = cloud.width * wrapMargin
            let path = 1 + 2 * margin
            let along = (cloud.phase * path + time / layer.crossing).truncatingRemainder(dividingBy: path)
            let centreX = (along - margin) * width
            let centreY = cloud.y * height
            let span = cloud.width * width
            for (puffIndex, shape) in shapes[cloud.shape].enumerated() {
                let period = 18 + 20 * forgeAsciiHash(cloudIndex, puffIndex, 1)
                let phase = 2 * .pi * forgeAsciiHash(cloudIndex, puffIndex, 2)
                let wander = 2 * .pi * forgeAsciiHash(cloudIndex, puffIndex, 3)
                let breath = sin(time * 2 * .pi / period + phase)
                let sway = time * 2 * .pi / (period * 1.7) + wander
                puffs.append(Puff(x: centreX + (shape.dx + 0.03 * sin(sway)) * span,
                                  y: centreY + (shape.dy + 0.02 * cos(sway)) * span,
                                  r: shape.r * span * (1 + 0.2 * breath),
                                  base: centreY + baseLine * span,
                                  softness: baseSoftness * span,
                                  layer: cloud.layer))
            }
        }
        return puffs
    }

    /// A twinkling speck of sky for a few open cells: "·", "." or nothing, changing slowly.
    private static func speck(col: Int, row: Int, yFraction: Double, time: Double) -> Character? {
        guard forgeAsciiHash(col, row, 11) < 0.03 * (1 - 0.75 * yFraction) else { return nil }
        let period = 7 + 7 * forgeAsciiHash(col, row, 12)
        let phase = forgeAsciiHash(col, row, 13)
        let twinkle = sin(2 * .pi * (time / period + phase))
        if twinkle > 0.45 { return "·" }
        if twinkle > -0.35 { return "." }
        return nil
    }

    // MARK: - Noise

    /// Two octaves of value noise in 0…1 that cross-fade between seeded slices over time, so the texture boils
    /// rather than only sliding.
    private static func boilingNoise(x: Double, y: Double, time: Double, seed: Int) -> Double {
        let slice = time / 9 + Double(seed) * 0.37
        let step = slice.rounded(.down)
        let blend = smoothstep(slice - step)
        let first = Int(step)
        func octaves(_ s: Int) -> Double {
            0.65 * valueNoise(x: x, y: y, seed: s) + 0.35 * valueNoise(x: x * 2.1 + 5.3, y: y * 2.1 + 1.7, seed: s &+ 7_919)
        }
        let s0 = seed &* 1_000_003 &+ first
        return octaves(s0) * (1 - blend) + octaves(s0 &+ 1) * blend
    }

    /// Smoothly interpolated noise over an integer lattice, in 0…1.
    private static func valueNoise(x: Double, y: Double, seed: Int) -> Double {
        let fx = x.rounded(.down), fy = y.rounded(.down)
        let ix = Int(fx), iy = Int(fy)
        let tx = smoothstep(x - fx), ty = smoothstep(y - fy)
        let a = forgeAsciiHash(ix, iy, seed), b = forgeAsciiHash(ix &+ 1, iy, seed)
        let c = forgeAsciiHash(ix, iy &+ 1, seed), d = forgeAsciiHash(ix &+ 1, iy &+ 1, seed)
        let top = a + (b - a) * tx, bottom = c + (d - c) * tx
        return top + (bottom - top) * ty
    }

    /// Hermite easing of `t` clamped to 0…1.
    private static func smoothstep(_ t: Double) -> Double {
        let c = min(max(t, 0), 1)
        return c * c * (3 - 2 * c)
    }
}
#endif
