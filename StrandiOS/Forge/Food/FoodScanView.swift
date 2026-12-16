#if os(iOS)
import SwiftUI
import VisionKit
import StrandCore
import StrandImport
import StrandDesign

/// Scanning a product: the barcode on the phone (VisionKit), then the wearer's own foods, the downloaded packs,
/// Open Food Facts online when allowed, and otherwise the nutrition label in a form the wearer checks.
struct FoodScanView: View {
    let found: (FoodItem) -> Void

    enum Stage: Equatable { case scanning, looking(String), label(String?) }

    @EnvironmentObject private var repo: Repository
    @Environment(\.dismiss) private var dismiss
    @State private var stage: Stage = .scanning
    @State private var manualCode = ""

    var body: some View {
        NavigationStack {
            Group {
                switch stage {
                case .scanning:
                    VStack(spacing: 0) {
                        if DataScannerViewController.isSupported && DataScannerViewController.isAvailable {
                            FoodBarcodeScanner(onCode: lookUp).frame(maxHeight: .infinity)
                        } else {
                            ForgeEmptyState(section: .nutrition, title: String(localized: "Scanner not available"),
                                            message: String(localized: "Type the number under the barcode instead."))
                                .padding(NoopMetrics.space4)
                                .frame(maxHeight: .infinity)
                        }
                        // Typing the number: an inset field with stable digits and the lookup beside it, both 48 points.
                        HStack(spacing: NoopMetrics.space2) {
                            TextField("Barcode number", text: $manualCode).keyboardType(.numberPad)
                                .textFieldStyle(.plain)
                                .font(ForgeFont.body)
                                .monospacedDigit()
                                .padding(.horizontal, NoopMetrics.space3)
                                .frame(minHeight: 48)
                                .background(RoundedRectangle(cornerRadius: ForgeRadius.card, style: .continuous)
                                    .fill(ForgeColor.raised))
                            Button("Look up", action: lookUpManual).disabled(manualCode.count < 6)
                                .buttonStyle(ForgeSecondaryButtonStyle(tint: ForgeSection.nutrition.accent))
                                .fixedSize(horizontal: true, vertical: false)
                        }
                        .padding(NoopMetrics.space4)
                        Button("Enter a label without barcode", action: labelWithoutBarcode)
                            .font(ForgeFont.body.weight(.semibold))
                            .frame(minHeight: 44)
                            .padding(.bottom, NoopMetrics.space4)
                    }
                case .looking(let code):
                    // The wait as the glyph ramp, with the number being looked up in stable digits.
                    VStack(spacing: NoopMetrics.space3) {
                        ForgeWorkingGlyphs(tint: ForgeSection.nutrition.accent)
                        Text("Looking up \(code)").font(ForgeFont.body).foregroundStyle(ForgeColor.secondary)
                            .monospacedDigit()
                            .multilineTextAlignment(.center)
                    }
                    .padding(NoopMetrics.space4)
                    .frame(maxWidth: .infinity, maxHeight: .infinity)
                case .label(let code):
                    FoodLabelForm(barcode: code, saved: found)
                }
            }
            .navigationTitle("Scan")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar { ToolbarItem(placement: .cancellationAction) { Button("Close", action: close) } }
        }
        // The Nutrition tab's own ink for Close and the text actions (one colour per place, review 2026-11-28).
        .tint(ForgeSection.nutrition.accent)
    }

    private func close() { dismiss() }
    private func lookUpManual() { lookUp(manualCode) }
    private func labelWithoutBarcode() { stage = .label(nil) }

    private func lookUp(_ code: String) {
        let digits = code.filter(\.isNumber)
        guard digits.count >= 6, stage == .scanning else { return }
        stage = .looking(digits)
        Task {
            guard let store = await repo.storeHandle() else { return }
            if let item = await FoodLibrary.item(store: store, barcode: digits) { found(item); return }
            if FoodProductDataPrefs.looksUpOnline,
               let online = try? await FoodOnline.product(barcode: digits, language: FoodProductDataPrefs.language) {
                found(await FoodLibrary.preferKept(store: store, [online]).first ?? online)
                return
            }
            stage = .label(digits)
        }
    }
}
#endif
