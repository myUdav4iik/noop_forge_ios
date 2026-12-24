#if os(iOS)
import SwiftUI
import StrandDesign
import StrandAnalytics

/// The heart page's vitals against the wearer's usual: the sentence over them, then one band per vital with the
/// night's value large, its distance from the usual, and the dot on the band. Everything comes from the shared
/// vitals snapshot (`ForgeVitalsReadout`), the one the Health tab's tiles and head read, so a dot inside the band
/// here is a tile that says "In your range" there.
struct ForgeVitalBandsSection: View {
    let snapshot: ForgeVitalsReadout.Snapshot?
    let recalculating: Bool

    private var shown: [BodyVitalReading] {
        guard let snapshot else { return [] }
        return ForgeVitalsReadout.Snapshot.bandedKeys.compactMap { key in
            snapshot.reading(key).flatMap { $0.value == nil ? nil : $0 }
        }
    }

    /// The vitals with nothing current, named once at the foot of the card rather than as empty rows.
    private var missing: [String] {
        guard let snapshot else { return [] }
        return ForgeVitalsReadout.Snapshot.bandedKeys.compactMap { key in
            guard let r = snapshot.reading(key), r.value == nil else { return nil }
            return ForgeHealthView.plainLabel(r)
        }
    }

    var body: some View {
        let head = ForgeVitalsReadout.head(snapshot, recalculating: recalculating)
        let rows = shown
        VStack(alignment: .leading, spacing: NoopMetrics.space3) {
            VStack(alignment: .leading, spacing: NoopMetrics.space1) {
                Text("Against your usual").font(.system(.subheadline, weight: .medium)).foregroundStyle(ForgeColor.secondary)
                Text(head.title).font(.system(.title2, weight: .bold)).foregroundStyle(ForgeColor.text)
                    .fixedSize(horizontal: false, vertical: true)
                    .accessibilityAddTraits(.isHeader)
                if let detail = head.detail {
                    Text(detail).font(ForgeFont.caption).foregroundStyle(ForgeColor.secondary)
                        .fixedSize(horizontal: false, vertical: true)
                }
            }
            .padding(.horizontal, 4)

            if !(snapshot?.key.loaded ?? false), rows.isEmpty {
                ForgeLinesLoading(lines: 4).forgeCard(radius: ForgeRadius.card, padding: 16)
            } else if let snapshot, !rows.isEmpty {
                VStack(alignment: .leading, spacing: 0) {
                    ForEach(Array(rows.enumerated()), id: \.element.key) { index, r in
                        if index > 0 { ForgeRowDivider(inset: 0) }
                        ForgeVitalBandRow(reading: r, band: snapshot.bands[r.key],
                                          recencyLine: ForgeVitalsReadout.recencyLine(snapshot.recency(r.key),
                                                                                      todayKey: snapshot.todayKey))
                    }
                    let missing = self.missing
                    if !missing.isEmpty {
                        ForgeRowDivider(inset: 0)
                        Text("No recent reading: \(missing.joined(separator: ", "))")
                            .font(ForgeFont.caption).foregroundStyle(ForgeColor.tertiary)
                            .fixedSize(horizontal: false, vertical: true)
                            .padding(.vertical, NoopMetrics.space3)
                    }
                }
                .forgeCard(radius: ForgeRadius.card, padding: NoopMetrics.space4)

                // How to read the bands, once, under them. Where any band is still the typical adult range, the
                // second sentence says so instead of claiming the wearer's own nights.
                let typical = rows.contains { snapshot.bands[$0.key]?.result.basis == .population }
                Text(typical
                     ? String(localized: "A dot inside the shaded band means nothing unusual. Until there are enough nights, a band shows the typical adult range.")
                     : String(localized: "A dot inside the shaded band means nothing unusual. The band is where your own nights usually fall."))
                    .font(ForgeFont.caption).foregroundStyle(ForgeColor.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                    .padding(.horizontal, 4)
            }
        }
    }
}

/// One vital on its band: the name quiet, the value large, how far it sits from the usual, and the dot on the
/// shaded band with the usual marked.
struct ForgeVitalBandRow: View {
    let reading: BodyVitalReading
    let band: VitalReadout.UsualBand?
    /// "from 3 Dec" when the value is not from last night.
    let recencyLine: String?
    var isAlert = false

    private var value: Double? { reading.value }

    var body: some View {
        VStack(alignment: .leading, spacing: NoopMetrics.space2) {
            HStack(alignment: .firstTextBaseline, spacing: NoopMetrics.space2) {
                Text(ForgeHealthView.plainLabel(reading))
                    .font(isAlert ? .headline : .system(.subheadline, weight: .medium))
                    .foregroundStyle(isAlert ? ForgeColor.text : ForgeColor.secondary)
                    .fixedSize(horizontal: false, vertical: true)
                Spacer(minLength: 8)
                if let recencyLine {
                    Text(recencyLine).font(ForgeFont.dialLabel).foregroundStyle(ForgeColor.tertiary).lineLimit(1)
                }
                if let verdict {
                    Text(verbatim: verdict.word)
                        .font(.system(.caption, weight: .semibold))
                        .foregroundStyle(verdict.inside ? ForgeColor.chargeInk : ForgeColor.effortInk)
                        .padding(.horizontal, NoopMetrics.space2).padding(.vertical, NoopMetrics.spaceHalf)
                        .background(Capsule().fill((verdict.inside ? ForgeColor.chargeInk : ForgeColor.effortInk).opacity(ForgeOpacity.wash)))
                        .lineLimit(1)
                }
            }
            HStack(alignment: .firstTextBaseline, spacing: NoopMetrics.space2) {
                ForgeReadout(value: value.map(reading.format), unit: reading.unit, size: 30)
                Spacer(minLength: NoopMetrics.space2)
                Text(verbatim: deviationText)
                    .font(ForgeFont.metadata)
                    .foregroundStyle(band.map { $0.isInside ? ForgeColor.secondary : ForgeColor.effortInk } ?? ForgeColor.secondary)
                    .lineLimit(1).minimumScaleFactor(0.8)
            }
            if let band, let value {
                let placed = ForgeToday.place(value, low: band.low, high: band.high)
                ForgeUsualBandTrack(position: placed.position, band: placed.band,
                                    usual: band.usualPosition(onTrack: placed.band),
                                    inside: band.isInside, usesAccent: isAlert)
            }
            if let recencyLine, isAlert {
                Text(recencyLine).font(ForgeFont.caption).foregroundStyle(ForgeColor.secondary)
            }
        }
        .padding(.vertical, NoopMetrics.space3)
        .accessibilityElement(children: .ignore)
        .accessibilityLabel(Text(verbatim: accessibilityText))
    }

    private func verdictInk(_ inside: Bool) -> Color {
        if isAlert { return ForgeColor.text }
        return inside ? ForgeColor.chargeInk : ForgeColor.effortInk
    }

    /// One word on the card, read before the number: inside the band is normal, outside it says which side.
    /// The same `isInside` the dot's colour reads, so the word and the dot cannot disagree.
    private var verdict: (word: String, inside: Bool)? {
        guard let band, let value else {
            return isAlert ? (String(localized: "Outside range"), false) : nil
        }
        if band.isInside { return (String(localized: "Normal"), true) }
        let above = value > (band.usual ?? (band.low + band.high) / 2)
        return (above ? String(localized: "Higher") : String(localized: "Lower"), false)
    }

    /// "+4 bpm vs usual", "Right at your usual", or the typical range while there is no usual yet.
    private var deviationText: String {
        guard let band, let value else { return isAlert ? "" : reading.stateText }
        let fahrenheit = reading.key == "skin" && ForgeToday.readerTemperatureUnit == .fahrenheit
        if let offset = band.offset(of: value) {
            let shown = fahrenheit ? offset * 9 / 5 : offset
            let text = Self.figure(abs(shown), key: reading.key)
            // Judged on the figure as printed: a change that rounds to nothing reads as none, not as "+0".
            let scale = pow(10, Double(Self.decimals(reading.key)))
            guard (abs(shown) * scale).rounded() != 0 else {
                return String(localized: "Right at your usual")
            }
            let figure = (shown > 0 ? "+" : "−") + text + " " + Self.unit(reading, fahrenheit: fahrenheit)
            return String(localized: "\(figure) vs usual")
        }
        func edge(_ c: Double) -> String {
            guard reading.key == "skin", fahrenheit else { return Self.figure(c, key: reading.key) }
            // An absolute wrist temperature converts whole; a change from the usual only scales.
            return Self.figure(VitalBands.isAbsoluteSkinTemp(band.low) ? c * 9 / 5 + 32 : c * 9 / 5, key: reading.key)
        }
        let span = String(localized: "\(edge(band.low)) to \(edge(band.high))")
        return String(localized: "Typical range \(span + " " + Self.unit(reading, fahrenheit: fahrenheit))")
    }

    private var accessibilityText: String {
        let label = ForgeHealthView.plainLabel(reading)
        guard let value else { return label }
        var parts = [label, "\(reading.format(value)) \(reading.unit)", deviationText, verdict?.word ?? reading.stateText]
        if let recencyLine { parts.append(recencyLine) }
        return parts.filter { !$0.isEmpty }.joined(separator: ", ")
    }

    /// Whole numbers for heart figures and blood oxygen, one decimal for breathing and skin temperature.
    private static func figure(_ v: Double, key: String) -> String {
        v.formatted(.number.precision(.fractionLength(decimals(key))).locale(AppLanguage.activeLocale))
    }

    private static func decimals(_ key: String) -> Int { key == "resp" || key == "skin" ? 1 : 0 }

    /// The unit a change is read in: a skin-temperature change is plain degrees, never "Δ°C vs usual".
    private static func unit(_ r: BodyVitalReading, fahrenheit: Bool) -> String {
        guard r.key == "skin" else { return r.unit }
        return fahrenheit ? "°F" : "°C"
    }
}

/// A value on a shaded band: the track, the band, the usual as a short upright mark and the value as a dot, in
/// the Charge page's marks. The dot is green inside the band and orange outside it, never a third colour.
struct ForgeUsualBandTrack: View {
    /// The value on a 0 to 100 track.
    let position: Double
    /// The band on the same track.
    let band: ClosedRange<Double>
    /// The usual on the same track, when there is one.
    var usual: Double? = nil
    let inside: Bool
    var usesAccent = false

    var body: some View {
        ForgeMeasuredTrack(position: position, band: band, usual: usual,
                           mark: inside ? ForgeColor.chargeInk : ForgeColor.effortInk)
    }
}

/// The measuring scale every factor and vital is placed on (Health, the score pages, Today's morning report): a hairline
/// with a tick every tenth and a taller one at both ends and the middle, the usual range shaded on it, the usual as a
/// short upright rule and the value as a dot. Positions run 0 to 100. Drawn once into a `Canvas`; the figures beside
/// it carry the reading, so it is hidden from VoiceOver.
struct ForgeMeasuredTrack: View {
    /// The value on a 0 to 100 track.
    let position: Double
    /// The usual range on the same track.
    var band: ClosedRange<Double>? = nil
    /// The usual on the same track.
    var usual: Double? = nil
    /// The dot's colour: what the value did (helps, holds back, neutral; inside or outside the band).
    let mark: Color
    /// The band and the usual rule.
    var bandTint: Color = ForgeColor.chargeInk

    var body: some View {
        Canvas { context, size in
            let w = size.width, mid = size.height / 2
            let dot: CGFloat = 12
            func x(_ v: Double) -> CGFloat { CGFloat(min(max(v, 0), 100) / 100) * w }
            if let band {
                let low = x(band.lowerBound)
                let rect = CGRect(x: min(low, w - 4), y: mid - 5, width: max(4, x(band.upperBound) - low), height: 10)
                context.fill(Path(roundedRect: rect, cornerRadius: 2, style: .continuous),
                             with: .color(bandTint.opacity(ForgeOpacity.band)))
            }
            var rule = Path()
            rule.move(to: CGPoint(x: 0, y: mid)); rule.addLine(to: CGPoint(x: w, y: mid))
            var minor = Path(), major = Path()
            for i in 0...10 {
                let tx = min(max(CGFloat(i) / 10 * w, 0.5), w - 0.5)
                if i % 5 == 0 {
                    major.move(to: CGPoint(x: tx, y: mid - 4)); major.addLine(to: CGPoint(x: tx, y: mid + 4))
                } else {
                    minor.move(to: CGPoint(x: tx, y: mid - 2)); minor.addLine(to: CGPoint(x: tx, y: mid + 2))
                }
            }
            context.stroke(rule, with: .color(ForgeColor.separator), lineWidth: NoopMetrics.hairlineWidth)
            context.stroke(minor, with: .color(ForgeColor.separator), lineWidth: NoopMetrics.hairlineWidth)
            context.stroke(major, with: .color(ForgeColor.tertiary), lineWidth: NoopMetrics.hairlineWidth)
            if let usual {
                var u = Path()
                let ux = min(max(x(usual), 1), w - 1)
                u.move(to: CGPoint(x: ux, y: mid - 8)); u.addLine(to: CGPoint(x: ux, y: mid + 8))
                context.stroke(u, with: .color(bandTint.opacity(0.7)), style: StrokeStyle(lineWidth: 1.5, lineCap: .round))
            }
            let cx = min(max(x(position), dot / 2), w - dot / 2)
            let circle = Path(ellipseIn: CGRect(x: cx - dot / 2, y: mid - dot / 2, width: dot, height: dot))
            context.fill(circle, with: .color(mark))
            context.stroke(circle, with: .color(ForgeColor.card), lineWidth: 2)
        }
        .frame(height: 18)
        .accessibilityHidden(true)
        .allowsHitTesting(false)
    }
}
#endif
