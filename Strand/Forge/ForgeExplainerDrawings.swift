import SwiftUI
import StrandDesign

// Pictures that explain a figure, opened from its info symbol or set beside its explanation. Each is drawn
// here rather than shipped as an image, so it follows light, dark and the colour profile, and its few words
// are translated with the app. They illustrate how a measure works; none shows the wearer's own data.

/// The soft tinted panel every explaining picture sits on. Hidden from VoiceOver, the text beside it says
/// the same.
struct ExplainerPanel<Content: View>: View {
    let tint: Color
    var height: CGFloat = 176
    @ViewBuilder var content: () -> Content

    var body: some View {
        content()
            .padding(16)
            .frame(maxWidth: .infinity)
            .frame(height: height)
            .background(
                RoundedRectangle(cornerRadius: 22, style: .continuous)
                    .fill(LinearGradient(colors: [tint.opacity(0.18), tint.opacity(0.05)],
                                         startPoint: .topLeading, endPoint: .bottomTrailing))
            )
            .accessibilityHidden(true)
    }
}

/// A picture with its title and short text, as a sheet.
struct ExplainerSheet<Picture: View>: View {
    let title: String
    let text: String
    @ViewBuilder var picture: () -> Picture
    @Environment(\.dismiss) private var dismiss

    var body: some View {
        NavigationStack {
            ScrollView {
                VStack(alignment: .leading, spacing: 16) {
                    picture()
                    Text(title)
                        .font(StrandFont.title2)
                        .foregroundStyle(StrandPalette.textPrimary)
                        .accessibilityAddTraits(.isHeader)
                    Text(text)
                        .font(StrandFont.body)
                        .foregroundStyle(StrandPalette.textSecondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
                .padding(16)
            }
            .background(StrandPalette.surfaceBase.ignoresSafeArea())
            .toolbar {
                ToolbarItem(placement: .confirmationAction) { Button("Done") { dismiss() } }
            }
        }
        .presentationDetents([.medium, .large])
    }
}

/// The info symbol that opens a picture.
struct ExplainerInfoButton<Picture: View>: View {
    let title: String
    let text: String
    @ViewBuilder var picture: () -> Picture
    @State private var open = false

    var body: some View {
        Button { open = true } label: {
            Image(systemName: "info.circle")
                .font(StrandFont.subhead.weight(.semibold))
                .foregroundStyle(StrandPalette.textSecondary)
                .frame(width: 44, height: 44)
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityLabel(Text("What this means"))
        .sheet(isPresented: $open) { ExplainerSheet(title: title, text: text, picture: picture) }
    }
}

// MARK: - Heartbeats

/// One heartbeat trace: a beat at each position along the width, the rest flat.
private struct BeatTrace: Shape {
    /// Where each beat's peak falls, 0 to 1 along the width.
    let beats: [CGFloat]

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let mid = rect.midY + rect.height * 0.22
        let tall = rect.height * 0.62
        let unit = rect.width * 0.018
        path.move(to: CGPoint(x: rect.minX, y: mid))
        for beat in beats {
            let x = rect.minX + beat * rect.width
            path.addLine(to: CGPoint(x: x - unit * 3.2, y: mid))
            path.addQuadCurve(to: CGPoint(x: x - unit * 1.4, y: mid),
                              control: CGPoint(x: x - unit * 2.3, y: mid - tall * 0.13))
            path.addLine(to: CGPoint(x: x - unit * 0.6, y: mid + tall * 0.12))
            path.addLine(to: CGPoint(x: x, y: mid - tall))
            path.addLine(to: CGPoint(x: x + unit * 0.7, y: mid + tall * 0.2))
            path.addLine(to: CGPoint(x: x + unit * 1.5, y: mid))
            path.addQuadCurve(to: CGPoint(x: x + unit * 4, y: mid),
                              control: CGPoint(x: x + unit * 2.8, y: mid - tall * 0.2))
        }
        path.addLine(to: CGPoint(x: rect.maxX, y: mid))
        return path
    }
}

/// The gaps between heartbeats are not equal, and that spread is what HRV measures.
struct ExplainerHeartbeats: View {
    private let beats: [CGFloat] = [0.1, 0.33, 0.6, 0.81]
    private let gaps = ["820 ms", "910 ms", "760 ms"]
    private var tint: Color { StrandPalette.chargeColor }

    var body: some View {
        ExplainerPanel(tint: tint) {
            GeometryReader { geo in
                let w = geo.size.width
                ZStack(alignment: .topLeading) {
                    BeatTrace(beats: beats)
                        .stroke(tint, style: StrokeStyle(lineWidth: 2.2, lineCap: .round, lineJoin: .round))
                        .shadow(color: tint.opacity(0.45), radius: 5)
                        .frame(height: geo.size.height - 34)
                    ForEach(gaps.indices, id: \.self) { i in
                        let a = beats[i] * w
                        let b = beats[i + 1] * w
                        VStack(spacing: 3) {
                            Rectangle().fill(StrandPalette.textTertiary).frame(height: 1)
                                .overlay(alignment: .leading) { tick }
                                .overlay(alignment: .trailing) { tick }
                            Text(verbatim: gaps[i])
                                .font(StrandFont.caption.weight(.semibold).monospacedDigit())
                                .foregroundStyle(StrandPalette.textPrimary)
                                .lineLimit(1).minimumScaleFactor(0.7)
                        }
                        .frame(width: b - a - 6)
                        .offset(x: a + 3, y: geo.size.height - 26)
                    }
                }
            }
        }
    }

    private var tick: some View {
        Rectangle().fill(StrandPalette.textTertiary).frame(width: 1, height: 7)
    }
}

/// A calm heart beside a tense one: slower with lively gaps, faster with even ones.
struct ExplainerStressHearts: View {
    private var calm: Color { StrandPalette.chargeColor }
    private var tense: Color { StrandPalette.effortColor }

    var body: some View {
        ExplainerPanel(tint: tense, height: 190) {
            VStack(alignment: .leading, spacing: 8) {
                lane(String(localized: "Calm"), calm, beats: [0.12, 0.36, 0.66, 0.9])
                lane(String(localized: "Tense"), tense, beats: [0.09, 0.25, 0.41, 0.57, 0.73, 0.89])
            }
        }
    }

    private func lane(_ name: String, _ tint: Color, beats: [CGFloat]) -> some View {
        VStack(alignment: .leading, spacing: 2) {
            Text(name).font(StrandFont.caption.weight(.semibold)).foregroundStyle(StrandPalette.textPrimary)
            BeatTrace(beats: beats)
                .stroke(tint, style: StrokeStyle(lineWidth: 2, lineCap: .round, lineJoin: .round))
                .shadow(color: tint.opacity(0.4), radius: 4)
        }
    }
}

// MARK: - Scores

/// What flows into a score, drawn in characters: each input on a leader that thickens as it runs into a rail, the rail
/// into the score's ring, and the ring itself built from the glyph ramp. It shows how a score is made up, not a
/// reading: the ring's fill is the same illustration for every score.
struct ExplainerScoreInputs: View {
    let domain: DomainTheme
    let inputs: [String]

    var body: some View {
        ExplainerPanel(tint: domain.color) {
            ScoreInputsGlyphs(name: domain.productName, inputs: inputs, tint: domain.color)
        }
    }

    static var charge: ExplainerScoreInputs {
        .init(domain: .charge, inputs: [String(localized: "HRV"), String(localized: "Resting heart rate"),
                                        String(localized: "Sleep"), String(localized: "Breathing"),
                                        String(localized: "Skin temperature")])
    }

    static var effort: ExplainerScoreInputs {
        .init(domain: .effort, inputs: [String(localized: "Heart rate"), String(localized: "Time"),
                                        String(localized: "Strength rating")])
    }

    static var rest: ExplainerScoreInputs {
        .init(domain: .rest, inputs: [String(localized: "How long"), String(localized: "How well"),
                                      String(localized: "How regular"), String(localized: "Deep and REM")])
    }
}

/// The score-inputs picture, drawn once into a `Canvas` on the 7 × 9 cell grid of the ASCII scenes (no view per glyph).
/// The inputs sit on rows spread over the height; their leaders run `. : - =` towards a `+ | +` rail, which feeds the
/// ring through one arrow on the ring's own row, so every mark lands on the grid.
private struct ScoreInputsGlyphs: View {
    let name: String
    let inputs: [String]
    let tint: Color

    /// How far round the ring is drawn filled.
    private static let fill = 0.72
    private static let cellWidth: CGFloat = 7
    private static let cellHeight: CGFloat = 9

    var body: some View {
        Canvas { context, size in
            let cw = Self.cellWidth, ch = Self.cellHeight
            let columns = Int(size.width / cw), rows = Int(size.height / ch)
            guard columns > 16, rows > 6, !inputs.isEmpty else { return }
            // Sized from the cell, as the scenes are: art, not text, so it follows the grid rather than Dynamic Type.
            let glyphFont = Font.system(size: cw * 1.72, weight: .semibold, design: .monospaced)
            // 0 the empty track, 1 the threads, 2 the filled ring, 3 the faint start of a leader.
            let inks = [tint.opacity(0.28), tint.opacity(0.6), tint, StrandPalette.textTertiary]
            var cache: [Int: GraphicsContext.ResolvedText] = [:]
            func put(_ glyph: Int, ink: Int, column: Int, row: Int) {
                guard (0..<columns).contains(column), (0..<rows).contains(row) else { return }
                let key = ink * 16 + glyph
                let text = cache[key] ?? context.resolve(
                    Text(verbatim: ForgeAsciiRamp.glyphs[glyph]).font(glyphFont).foregroundColor(inks[ink]))
                cache[key] = text
                context.draw(text, at: CGPoint(x: (CGFloat(column) + 0.5) * cw, y: (CGFloat(row) + 0.5) * ch))
            }
            let dot = 0, colon = 1, dash = 2, plus = 4

            // The ring, centred on a row so the arrow meets it square.
            let middle = rows / 2
            let diameter = min(CGFloat(rows - 2) * ch, size.width * 0.42)
            let radius = diameter / 2
            let center = CGPoint(x: size.width - radius - cw * 1.5, y: (CGFloat(middle) + 0.5) * ch)
            let band = cw * 1.25
            let firstRingColumn = max(0, Int((center.x - radius - band * 2.6) / cw))
            for row in 0..<rows {
                for column in firstRingColumn..<columns {
                    let dx = (CGFloat(column) + 0.5) * cw - center.x
                    let dy = (CGFloat(row) + 0.5) * ch - center.y
                    let off = abs((dx * dx + dy * dy).squareRoot() - radius)
                    // Clockwise from twelve o'clock, as the score rings fill.
                    var turn = Double(atan2(dx, -dy)) / (2 * .pi)
                    if turn < 0 { turn += 1 }
                    if turn <= Self.fill {
                        if off < band {
                            put(ForgeAsciiRamp.glyph(for: 0.62 + 0.38 * Double(1 - off / band)), ink: 2,
                                column: column, row: row)
                        } else if off < band * 2.6 {
                            // The glow breaks into specks with distance, as the scenes' halos do.
                            let glow = Double(1 - (off - band) / (band * 1.6))
                            if ForgeAscii.hash(column &+ 11, row &+ 5) < glow * 0.5 {
                                put(glow > 0.5 ? colon : dot, ink: 1, column: column, row: row)
                            }
                        }
                    } else if off < band * 0.8 {
                        put(off < band * 0.35 ? colon : dot, ink: 0, column: column, row: row)
                    }
                }
            }
            let title = context.resolve(Text(verbatim: name).font(StrandFont.mono.weight(.semibold))
                .foregroundColor(StrandPalette.textPrimary))
            drawFitted(title, in: context, at: center, anchor: .center, width: diameter - band * 2 - cw * 2)

            // The rail and the arrow into the ring.
            let ringEdge = Int((center.x - radius - band) / cw)
            let rail = max(4, ringEdge - 5)
            let top = 1, bottom = rows - 2
            let inputRows: [Int] = inputs.count == 1 ? [middle] : inputs.indices.map { i in
                top + Int((Double(bottom - top) * Double(i) / Double(inputs.count - 1)).rounded())
            }
            let railRows = min(inputRows.first ?? middle, middle)...max(inputRows.last ?? middle, middle)
            for row in railRows {
                let joint = row == middle || inputRows.contains(row)
                if joint { put(plus, ink: 2, column: rail, row: row) } else {
                    context.draw(context.resolve(Text(verbatim: "|").font(glyphFont).foregroundColor(inks[1])),
                                 at: CGPoint(x: (CGFloat(rail) + 0.5) * cw, y: (CGFloat(row) + 0.5) * ch))
                }
            }
            for column in (rail + 1)..<max(rail + 2, ringEdge) { put(dash, ink: 1, column: column, row: middle) }
            context.draw(context.resolve(Text(verbatim: ">").font(glyphFont).foregroundColor(tint)),
                         at: CGPoint(x: (CGFloat(max(rail + 1, ringEdge - 1)) + 0.5) * cw, y: (CGFloat(middle) + 0.5) * ch))

            // Each input, and its leader thickening towards the rail.
            for (i, row) in inputRows.enumerated() {
                let label = context.resolve(Text(verbatim: inputs[i]).font(StrandFont.mono)
                    .foregroundColor(StrandPalette.textPrimary))
                let y = (CGFloat(row) + 0.5) * ch
                let used = drawFitted(label, in: context, at: CGPoint(x: 0, y: y), anchor: .leading,
                                      width: CGFloat(rail - 2) * cw)
                let first = Int((used / cw).rounded(.up)) + 1
                guard first < rail else { continue }
                for column in first..<rail {
                    let run = Double(column - first + 1) / Double(rail - first)
                    put(min(Int(run * 4), 3), ink: run < 0.35 ? 3 : 1, column: column, row: row)
                }
            }
        }
    }

    /// Draws `text`, shrunk to `width` when a long translation would run into the rail or out of the ring; returns the
    /// width it took.
    @discardableResult
    private func drawFitted(_ text: GraphicsContext.ResolvedText, in context: GraphicsContext, at point: CGPoint,
                            anchor: UnitPoint, width: CGFloat) -> CGFloat {
        let natural = text.measure(in: CGSize(width: CGFloat.greatestFiniteMagnitude, height: 64)).width
        let scale = natural > width && natural > 0 ? max(0.5, width / natural) : 1
        var copy = context
        copy.translateBy(x: point.x, y: point.y)
        copy.scaleBy(x: scale, y: scale)
        copy.draw(text, at: .zero, anchor: anchor)
        return natural * scale
    }
}

// MARK: - Training

/// Weeks of load against the wearer's usual band, the newest week picked out.
struct ExplainerLoadBand: View {
    let tint: Color
    private let weeks: [CGFloat] = [0.44, 0.52, 0.48, 0.6, 0.5, 0.56, 0.54, 0.74]
    private let band: ClosedRange<CGFloat> = 0.42...0.64

    var body: some View {
        ExplainerPanel(tint: tint) {
            GeometryReader { geo in
                let h = geo.size.height
                ZStack(alignment: .bottom) {
                    VStack(spacing: 0) {
                        Color.clear.frame(height: h * (1 - band.upperBound))
                        Rectangle().fill(tint.opacity(0.18))
                            .overlay(alignment: .topLeading) {
                                Text("Your usual")
                                    .font(StrandFont.caption.weight(.semibold))
                                    .foregroundStyle(StrandPalette.textPrimary)
                                    .padding(.horizontal, 6).padding(.top, 2)
                            }
                            .frame(height: h * (band.upperBound - band.lowerBound))
                        Color.clear.frame(height: h * band.lowerBound)
                    }
                    HStack(alignment: .bottom, spacing: 8) {
                        ForEach(weeks.indices, id: \.self) { i in
                            RoundedRectangle(cornerRadius: 5, style: .continuous)
                                .fill(i == weeks.count - 1 ? tint : tint.opacity(0.42))
                                .frame(height: h * weeks[i])
                                .shadow(color: i == weeks.count - 1 ? tint.opacity(0.5) : .clear, radius: 6)
                        }
                    }
                }
            }
        }
    }
}

/// A set counts for more the closer it comes to the point where no further repetition is possible.
struct ExplainerWeightedSets: View {
    private var tint: Color { StrandPalette.effortColor }
    private let heights: [CGFloat] = [0.2, 0.32, 0.48, 0.7, 1]

    var body: some View {
        ExplainerPanel(tint: tint) {
            VStack(spacing: 8) {
                GeometryReader { geo in
                    HStack(alignment: .bottom, spacing: 10) {
                        ForEach(heights.indices, id: \.self) { i in
                            RoundedRectangle(cornerRadius: 7, style: .continuous)
                                .fill(tint.opacity(0.28 + 0.18 * Double(i)))
                                .frame(height: geo.size.height * heights[i])
                                .shadow(color: i == heights.count - 1 ? tint.opacity(0.5) : .clear, radius: 7)
                        }
                    }
                    .frame(maxHeight: .infinity, alignment: .bottom)
                }
                HStack {
                    Text("Many left in the tank")
                    Spacer()
                    Text("None left")
                }
                .font(StrandFont.caption.weight(.semibold))
                .foregroundStyle(StrandPalette.textPrimary)
                .lineLimit(1).minimumScaleFactor(0.75)
            }
        }
    }
}

// MARK: - Sleep

/// A typical night's stages: deep sleep mostly early, REM mostly towards morning.
struct ExplainerNightStages: View {
    private struct Block { let lane: Int; let length: CGFloat }
    private let blocks: [Block] = [
        .init(lane: 2, length: 0.05), .init(lane: 3, length: 0.13), .init(lane: 2, length: 0.05), .init(lane: 1, length: 0.03),
        .init(lane: 2, length: 0.07), .init(lane: 3, length: 0.1), .init(lane: 2, length: 0.06), .init(lane: 1, length: 0.06),
        .init(lane: 0, length: 0.012), .init(lane: 2, length: 0.09), .init(lane: 3, length: 0.03), .init(lane: 2, length: 0.07),
        .init(lane: 1, length: 0.1), .init(lane: 0, length: 0.012), .init(lane: 2, length: 0.05), .init(lane: 1, length: 0.086)
    ]

    private func color(_ lane: Int) -> Color {
        switch lane {
        case 0: return StrandPalette.sleepAwake
        case 1: return StrandPalette.sleepREM
        case 2: return StrandPalette.sleepLight
        default: return StrandPalette.sleepDeep
        }
    }

    var body: some View {
        ExplainerPanel(tint: StrandPalette.restColor, height: 190) {
            HStack(spacing: 10) {
                VStack(alignment: .leading, spacing: 0) {
                    laneName(String(localized: "Awake"))
                    laneName(String(localized: "REM"))
                    laneName(String(localized: "Light"))
                    laneName(String(localized: "Deep"))
                }
                GeometryReader { geo in
                    let laneHeight = geo.size.height / 4
                    let total = blocks.reduce(0) { $0 + $1.length }
                    let unit = geo.size.width / total
                    ForEach(blocks.indices, id: \.self) { i in
                        let x = blocks[..<i].reduce(0) { $0 + $1.length } * unit
                        RoundedRectangle(cornerRadius: 4, style: .continuous)
                            .fill(color(blocks[i].lane))
                            .frame(width: max(blocks[i].length * unit - 1, 3), height: laneHeight - 10)
                            .offset(x: x, y: CGFloat(blocks[i].lane) * laneHeight + 5)
                    }
                }
            }
        }
    }

    private func laneName(_ name: String) -> some View {
        Text(verbatim: name)
            .font(StrandFont.caption.weight(.semibold))
            .foregroundStyle(StrandPalette.textPrimary)
            .lineLimit(1).minimumScaleFactor(0.75)
            .frame(maxHeight: .infinity)
    }
}

// MARK: - Body

/// Where the tape goes for the body-fat estimate. The hip belongs to one of the two formulas only.
struct ExplainerBodyTape: View {
    let showsHips: Bool
    private var tint: Color { StrandPalette.accent }

    var body: some View {
        ExplainerPanel(tint: tint, height: 210) {
            GeometryReader { geo in
                let h = geo.size.height
                ZStack {
                    Image(systemName: "figure.stand")
                        .resizable()
                        .scaledToFit()
                        .foregroundStyle(StrandPalette.textTertiary)
                        .frame(height: h)
                    tape(String(localized: "Around the neck"), y: h * 0.2, width: geo.size.width, length: 18)
                    tape(String(localized: "Around the waist"), y: h * 0.43, width: geo.size.width, length: 40)
                    if showsHips {
                        tape(String(localized: "Around the hips"), y: h * 0.53, width: geo.size.width, length: 42)
                    }
                }
            }
        }
    }

    private func tape(_ name: String, y: CGFloat, width: CGFloat, length: CGFloat) -> some View {
        HStack(spacing: 0) {
            Capsule().fill(tint).frame(width: length, height: 3).shadow(color: tint.opacity(0.5), radius: 3)
            Rectangle().fill(tint.opacity(0.45)).frame(width: 52 - length / 2, height: 1)
            Text(verbatim: name)
                .font(StrandFont.caption.weight(.semibold))
                .foregroundStyle(StrandPalette.textPrimary)
                .lineLimit(1).minimumScaleFactor(0.7)
                .padding(.leading, 6)
        }
        .padding(.leading, width / 2 - length / 2)
        .frame(width: width, alignment: .leading)
        .position(x: width / 2, y: y)
    }
}

// MARK: - Breathing

/// The shape of a breath: a square with four equal sides, or a wave with one even swing.
struct ExplainerBreathShapes: View {
    private var tint: Color { StrandPalette.metricCyan }

    var body: some View {
        ExplainerPanel(tint: tint, height: 186) {
            HStack(spacing: 22) {
                VStack(spacing: 8) {
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(tint, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                        .shadow(color: tint.opacity(0.5), radius: 5)
                        .overlay {
                            ZStack {
                                Text("In").frame(maxHeight: .infinity, alignment: .top)
                                Text("Hold").frame(maxWidth: .infinity, alignment: .trailing)
                                Text("Out").frame(maxHeight: .infinity, alignment: .bottom)
                                Text("Hold").frame(maxWidth: .infinity, alignment: .leading)
                            }
                            .font(StrandFont.caption.weight(.semibold))
                            .foregroundStyle(StrandPalette.textPrimary)
                            .lineLimit(1).minimumScaleFactor(0.7)
                            .padding(9)
                        }
                        .aspectRatio(1, contentMode: .fit)
                    Text(ExplainerRhythm.seconds([4, 4, 4, 4])).font(StrandFont.footnote.monospacedDigit()).foregroundStyle(StrandPalette.textSecondary)
                }
                VStack(spacing: 8) {
                    GeometryReader { geo in
                        ExplainerWave()
                            .stroke(tint, style: StrokeStyle(lineWidth: 3, lineCap: .round))
                            .shadow(color: tint.opacity(0.5), radius: 5)
                        // The first rise and fall named; the wave repeats them.
                        Text("In")
                            .position(x: geo.size.width * 0.08, y: geo.size.height * 0.2)
                        Text("Out")
                            .position(x: geo.size.width * 0.42, y: geo.size.height * 0.2)
                    }
                    .font(StrandFont.caption.weight(.semibold))
                    .foregroundStyle(StrandPalette.textPrimary)
                    Text(ExplainerRhythm.seconds([5.5, 5.5])).font(StrandFont.footnote.monospacedDigit()).foregroundStyle(StrandPalette.textSecondary)
                }
            }
        }
    }
}

private struct ExplainerWave: Shape {
    func path(in rect: CGRect) -> Path {
        var path = Path()
        let mid = rect.midY + 8
        let amp = rect.height * 0.3
        path.move(to: CGPoint(x: rect.minX, y: mid))
        let steps = 60
        for i in 1...steps {
            let t = CGFloat(i) / CGFloat(steps)
            path.addLine(to: CGPoint(x: rect.minX + t * rect.width, y: mid - sin(t * .pi * 4) * amp))
        }
        return path
    }
}

// MARK: - Energy

/// The day's energy: what was burned, split in two, beside what was eaten.
struct ExplainerEnergyBars: View {
    private var resting: Color { StrandPalette.energyResting }
    private var everyday: Color { StrandPalette.energyEveryday }
    private var activity: Color { StrandPalette.energyActive }
    private var eaten: Color { StrandPalette.textPrimary }

    var body: some View {
        ExplainerPanel(tint: StrandPalette.energyHighlight, height: 150) {
            VStack(alignment: .leading, spacing: 12) {
                row(String(localized: "Burned")) {
                    GeometryReader { geo in
                        HStack(spacing: 2) {
                            segment(String(localized: "Resting"), resting).frame(width: geo.size.width * 0.52)
                            segment(String(localized: "Everyday"), everyday).frame(width: geo.size.width * 0.2)
                            segment(String(localized: "Active"), activity)
                        }
                    }
                }
                row(String(localized: "Eaten")) {
                    GeometryReader { geo in
                        Capsule().fill(eaten).frame(width: geo.size.width * 0.86)
                    }
                }
            }
        }
    }

    private func row<Bar: View>(_ name: String, @ViewBuilder bar: () -> Bar) -> some View {
        VStack(alignment: .leading, spacing: 4) {
            Text(verbatim: name).font(StrandFont.caption.weight(.semibold)).foregroundStyle(StrandPalette.textPrimary)
            bar().frame(height: 26)
        }
    }

    private func segment(_ name: String, _ tint: Color) -> some View {
        Capsule().fill(tint)
            .overlay {
                Text(verbatim: name)
                    .font(StrandFont.caption.weight(.semibold))
                    .foregroundStyle(.white)
                    .lineLimit(1).minimumScaleFactor(0.6)
                    .padding(.horizontal, 6)
            }
    }
}

/// Everyday burn: lying, sitting and standing still each cost a little more than the one before
/// (Mansoubi 2015: sitting about 1.3 to 1.45, standing about 1.6 times resting). Bars on one baseline, the
/// part above resting in the everyday colour, so the picture says what the number adds.
struct ExplainerEverydayBars: View {
    private let rows: [(LocalizedStringKey, Double)] = [("Lying", 1.0), ("Sitting", 1.35), ("Standing", 1.6)]

    var body: some View {
        ExplainerPanel(tint: StrandPalette.energyEveryday, height: 160) {
            VStack(alignment: .leading, spacing: 10) {
                ForEach(rows.indices, id: \.self) { index in
                    let row = rows[index]
                    HStack(spacing: 10) {
                        Text(row.0).font(StrandFont.caption.weight(.semibold))
                            .foregroundStyle(StrandPalette.textPrimary)
                            .frame(width: 76, alignment: .leading)
                        GeometryReader { geo in
                            let unit = geo.size.width / 1.7
                            HStack(spacing: 2) {
                                Capsule().fill(StrandPalette.energyResting).frame(width: unit)
                                if row.1 > 1 {
                                    Capsule().fill(StrandPalette.energyEveryday).frame(width: unit * (row.1 - 1))
                                }
                            }
                        }
                        .frame(height: 22)
                    }
                }
            }
        }
    }
}

// MARK: - ECG

/// Thumb and index finger of the free hand holding the strap's clasp at both sides.
struct ExplainerClaspFingers: View {
    var body: some View {
        Image("ecgClasp")
            .resizable()
            .aspectRatio(contentMode: .fit)
            .frame(maxWidth: 480)
            .clipShape(RoundedRectangle(cornerRadius: 22, style: .continuous))
            .frame(maxWidth: .infinity)
            .accessibilityHidden(true)
    }
}

/// A breathing rhythm as its phase lengths in seconds ("4 · 4 · 4 · 4 s"), numbers in the reader's locale.
enum ExplainerRhythm {
    static func seconds(_ phases: [Double]) -> String {
        let numbers = phases.map { $0.formatted(.number.locale(AppLanguage.activeLocale)) }
        return numbers.joined(separator: " · ") + " s"
    }
}
