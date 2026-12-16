#if os(iOS)
import SwiftUI
import StrandCore
import WhoopStore
import StrandDesign

/// Every badge: what earns it, and when it was earned.
struct FoodBadgesView: View {
    let summary: FoodBadges.Summary

    private let columns = [GridItem(.adaptive(minimum: 104), spacing: NoopMetrics.space4, alignment: .top)]

    var body: some View {
        ScrollView {
            VStack(alignment: .leading, spacing: NoopMetrics.space6) {
                if summary.streakDays >= 1 {
                    Label(String(localized: "\(summary.streakDays) days logged in a row"), systemImage: "flame.fill")
                        .font(ForgeFont.cardTitle).foregroundStyle(ForgeColor.effortInk)
                        .monospacedDigit()
                        .fixedSize(horizontal: false, vertical: true)
                }
                LazyVGrid(columns: columns, spacing: NoopMetrics.space6) {
                    ForEach(FoodText.allBadges, id: \.self) { badge in
                        let earned = summary.earned.first { $0.badge == badge }
                        let earnedOn = earned.flatMap { WeightSeries.date(forDay: $0.day) }
                        VStack(spacing: NoopMetrics.space2) {
                            FoodBadgeMedal(badge: badge, earned: earned != nil)
                            Text(FoodText.badgeTitle(badge)).font(ForgeFont.caption.weight(.semibold))
                                .foregroundStyle(earned != nil ? ForgeColor.text : ForgeColor.secondary)
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                            // The day it was earned is a date, in the monospaced face; what earns it is a sentence.
                            Text(earnedOn?.formatted(date: .abbreviated, time: .omitted) ?? FoodText.badgeDetail(badge))
                                .font(earnedOn == nil ? .caption2 : ForgeFont.dialLabel).foregroundStyle(ForgeColor.secondary)
                                .multilineTextAlignment(.center)
                                .fixedSize(horizontal: false, vertical: true)
                        }
                        .frame(maxWidth: .infinity)
                        .accessibilityElement(children: .combine)
                    }
                }
                Text("A missed day a week does not break the run. Badges reward logging, eating well and keeping habits, never a bigger deficit.")
                    .font(ForgeFont.caption).foregroundStyle(ForgeColor.secondary)
                    .fixedSize(horizontal: false, vertical: true)
            }
            .padding(NoopMetrics.space4)
        }
        // The Nutrition pages' own backdrop, as the nutrients page (the wearer's photo or sky when chosen).
        .background(ForgeBackground(tab: .nutrition))
        .navigationTitle("Badges")
        .navigationBarTitleDisplayMode(.inline)
    }
}
#endif
