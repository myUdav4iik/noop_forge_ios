#if os(iOS)
import SwiftUI

/// The colours an ASCII scene draws with, resolved by the host for the current appearance. Scenes take them as
/// given and never pick colours of their own, so every scene follows the theme and the design tokens.
struct ForgeAsciiPalette: Equatable {
    /// The main glyph colour: a cloud's white, a fish's body, a dot.
    var ink: Color
    /// The sky's or the sea's blue, for edges, depth and the quieter glyphs.
    var accent: Color
    /// A warm colour for a few glyphs at most (a sun, an eye). Optional to use.
    var highlight: Color
    /// The page is dark (ink is light) or light (ink is dark).
    var dark: Bool
}

/// A moving picture made of characters, drawn behind Today (plan 9). A scene is a pure function of time: the same
/// `time` always gives the same frame, so a still background is one chosen frame and the animation never drifts
/// with the device's speed. Motion is characters changing place and shape (a fish swims across, a cloud's edge
/// thickens from "." to "#"), not a picture sliding.
///
/// Budget, because it runs behind a scrolling page on a phone: at most about 1,500 glyphs drawn per frame (skip
/// empty cells), no allocation proportional to the grid per frame beyond small arrays, no randomness that is not
/// seeded from position and time, and nothing stored between frames.
protocol ForgeAsciiAnimation {
    /// The frame shown when the background is static or motion is reduced, in seconds.
    static var stillTime: Double { get }
    /// Frames per second the scene wants; the host never runs faster than 12.
    static var framesPerSecond: Double { get }
    /// Draws one frame filling `size`. `time` is seconds from an arbitrary origin.
    static func draw(in context: inout GraphicsContext, size: CGSize, time: Double, palette: ForgeAsciiPalette)
}

/// The character grid a scene lays its glyphs on: cells sized for a monospaced font, centred in the frame.
struct ForgeAsciiGrid {
    let cell: CGSize
    let cols: Int
    let rows: Int
    let origin: CGPoint

    init(size: CGSize, fontSize: CGFloat) {
        // A monospaced glyph is about 0.6 of its size wide; a line about its size tall.
        let cell = CGSize(width: (fontSize * 0.62).rounded(.up), height: (fontSize * 1.15).rounded(.up))
        self.cell = cell
        cols = max(0, Int(size.width / cell.width))
        rows = max(0, Int(size.height / cell.height))
        origin = CGPoint(x: (size.width - CGFloat(cols) * cell.width) / 2,
                         y: (size.height - CGFloat(rows) * cell.height) / 2)
    }

    /// The centre of a cell.
    func point(col: Int, row: Int) -> CGPoint {
        CGPoint(x: origin.x + (CGFloat(col) + 0.5) * cell.width, y: origin.y + (CGFloat(row) + 0.5) * cell.height)
    }
}

/// Draws characters, resolving each character and colour pair once per frame rather than once per cell.
struct ForgeAsciiGlyphs {
    private struct Key: Hashable { let glyph: Character; let color: Color }
    private var cache: [Key: GraphicsContext.ResolvedText] = [:]
    private let font: Font

    init(fontSize: CGFloat, weight: Font.Weight = .semibold) {
        font = .system(size: fontSize, weight: weight, design: .monospaced)
    }

    /// Draws `glyph` centred at `point`. A space draws nothing.
    mutating func draw(_ glyph: Character, color: Color, opacity: Double = 1, at point: CGPoint,
                       in context: inout GraphicsContext) {
        guard glyph != " ", opacity > 0.01 else { return }
        let key = Key(glyph: glyph, color: color)
        let text: GraphicsContext.ResolvedText
        if let cached = cache[key] {
            text = cached
        } else {
            text = context.resolve(Text(verbatim: String(glyph)).font(font).foregroundStyle(color))
            cache[key] = text
        }
        if opacity >= 0.99 {
            context.draw(text, at: point)
        } else {
            var faded = context
            faded.opacity = opacity
            faded.draw(text, at: point)
        }
    }
}

/// A seeded hash in 0..<1 for any integer coordinates: the same inputs give the same value on every frame.
func forgeAsciiHash(_ a: Int, _ b: Int, _ c: Int = 0) -> Double {
    var h = UInt64(bitPattern: Int64(a &* 73_856_093 ^ b &* 19_349_663 ^ c &* 83_492_791))
    h ^= h >> 33; h = h &* 0xff51afd7ed558ccd; h ^= h >> 33; h = h &* 0xc4ceb9fe1a85ec53; h ^= h >> 33
    return Double(h % 1_000_000) / 1_000_000
}
#endif
