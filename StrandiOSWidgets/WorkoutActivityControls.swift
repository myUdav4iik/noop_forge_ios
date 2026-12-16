import SwiftUI
import AppIntents
import StrandDesign

private extension View {
    /// A control's face. While the phone's "New design" switch is on it follows the app's Forge buttons: a continuous
    /// rounded rectangle at the card radius, the one main action filled with the profile accent, the others on the
    /// inset tone with text in `forgeTint` (the accent unless the colour itself carries the meaning, as End's does).
    /// Otherwise the tinted capsule the control has always had.
    @ViewBuilder
    func activityControl(classicForeground: Color, classicFill: Color, forgeTint: Color? = nil,
                         primary: Bool = false) -> some View {
        if NOOPLiveActivity.forgeDesign {
            // `ForgeRadius.card` in the app (12 pt); the widget target does not compile the app's theme.
            let shape = RoundedRectangle(cornerRadius: NoopMetrics.space3, style: .continuous)
            let tint = forgeTint ?? StrandPalette.forgeAccent
            foregroundStyle(primary ? StrandPalette.forgeOnAccent : tint)
                .background(primary ? tint : NoopVisualStyle.inset, in: shape)
        } else {
            foregroundStyle(classicForeground)
                .background(classicFill, in: Capsule())
        }
    }
}

/// Pause/resume and End for a running cardio workout on the Lock Screen and in the expanded Dynamic Island.
/// Pause runs in place through `ToggleWorkoutPauseIntent`; End opens NOOP with the confirmation up, so an
/// accidental tap can pause a run but never finish it. In the redesign Pause takes the accent; End keeps the
/// critical colour, which says what it does.
struct WorkoutActivityControls: View {
    let workout: NOOPActivityAttributes.Workout

    private var isPaused: Bool { workout.pausedElapsedSeconds != nil }

    var body: some View {
        HStack(spacing: 8) {
            Button(intent: ToggleWorkoutPauseIntent()) {
                Label(isPaused ? "Resume" : "Pause", systemImage: isPaused ? "play.fill" : "pause.fill")
                    .font(.subheadline.weight(.semibold))
                    .frame(maxWidth: .infinity, minHeight: 40)
                    .activityControl(classicForeground: StrandPalette.effortColor,
                                     classicFill: StrandPalette.effortColor.opacity(0.22))
            }
            .buttonStyle(.plain)

            if let endURL = WorkoutActivityLink.endURL {
                Link(destination: endURL) {
                    Label("End", systemImage: "xmark")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: 40)
                        .activityControl(classicForeground: StrandPalette.statusCritical,
                                         classicFill: StrandPalette.statusCritical.opacity(0.22),
                                         forgeTint: StrandPalette.statusCritical)
                }
            }
        }
    }
}

/// Actions for the current strength set or rest. The activity carries exact identities so a stale
/// button cannot operate on a newer set or a replacement timer. In the redesign "Set done", the one main action,
/// is filled with the accent, and the rest adjustments are secondary buttons.
struct StrengthActivityControls: View {
    let workout: NOOPActivityAttributes.Workout

    var body: some View {
        if workout.pausedElapsedSeconds == nil, let session = workout.strengthSessionId {
            if let restEnd = workout.restEndsAt {
                HStack(spacing: NoopMetrics.space2) {
                    restButton("−15", session: session, end: restEnd, seconds: -15)
                    restButton("+15", session: session, end: restEnd, seconds: 15)
                    restButton("Skip", session: session, end: restEnd, seconds: 0)
                }
            } else if let next = workout.nextSet, next.canComplete {
                Button(intent: CompleteStrengthSetIntent(sessionId: session, setId: next.id)) {
                    Label("Set done", systemImage: "checkmark.circle.fill")
                        .font(.subheadline.weight(.semibold))
                        .frame(maxWidth: .infinity, minHeight: NoopMetrics.controlHeight)
                        .activityControl(classicForeground: StrandPalette.textPrimary,
                                         classicFill: StrandPalette.chargeColor, primary: true)
                }
                .buttonStyle(.plain)
            }
        }
    }

    private func restButton(_ title: LocalizedStringKey, session: String,
                            end: Date, seconds: Int) -> some View {
        Button(intent: AdjustStrengthRestIntent(sessionId: session,
                                                expectedEnd: Int(end.timeIntervalSince1970),
                                                seconds: seconds)) {
            Text(title)
                .font(.subheadline.weight(.semibold))
                .frame(maxWidth: .infinity, minHeight: NoopMetrics.controlHeight)
                .activityControl(classicForeground: StrandPalette.metricAmber,
                                 classicFill: StrandPalette.metricAmber.opacity(0.22))
        }
        .buttonStyle(.plain)
    }
}
