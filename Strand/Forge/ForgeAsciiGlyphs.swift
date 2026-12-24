import Foundation

// The glyph ramp and cell hash every piece of character art draws from: the iOS scenes (`ForgeAsciiArt`), the working
// glyphs, and the explaining pictures shared with macOS. Analysis migration required: no.

/// The glyph ramp, lightest first. STYLE.md's ramp has `0` and `8` in its dense end; in these small scenes a digit read
/// as a figure ("80" beside the moon looked like a reading, screenshot review 2026-12-14), so the dense end uses marks.
enum ForgeAsciiRamp {
    static let glyphs: [String] = [".", ":", "-", "=", "+", "*", "#", "%", "@", "@"]

    static func glyph(for density: Double) -> Int {
        min(glyphs.count - 1, max(0, Int(density * Double(glyphs.count))))
    }
}

enum ForgeAscii {
    /// A stable value in 0…1 for a cell, so specks fall in the same places on every draw.
    static func hash(_ x: Int, _ y: Int) -> Double {
        var h = UInt32(truncatingIfNeeded: x &* 374_761_393 &+ y &* 668_265_263)
        h = (h ^ (h >> 13)) &* 1_274_126_177
        h ^= h >> 16
        return Double(h) / Double(UInt32.max)
    }
}
