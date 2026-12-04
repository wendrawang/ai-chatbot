//
//  IntentStepCardTests.swift
//  TanyaAITests
//
//  Created by Wendra on 2/12/26.
//

import DesignKit
import SwiftUI
import Testing
import UIKit

@testable import TanyaAI

/// Wadah bersama kartu bertahap: validasi gagal tidak menyisakan ruang, validasi berjalan hanya titik loading, kartu
/// siap memuat progres dan isi langkah.
@MainActor
struct IntentStepCardTests {
    @Test
    func stageDecidesWhatTheRowShows() throws {
        try FontFace.registerFonts()
        let hidden = size(of: card(stage: .hidden))
        let validating = size(of: card(stage: .validating))
        let ready = size(of: card(stage: .ready))

        #expect(hidden.height == .zero)
        #expect(validating.height > .zero)
        #expect(ready.height > validating.height + contentHeight)
    }
}

// MARK: - Helpers

private extension IntentStepCardTests {
    var contentHeight: CGFloat { 120 }

    func card(stage: IntentCardStage) -> some View {
        IntentStepCard(
            title: .mutualFundTitle,
            subtitle: .mutualFundSubtitle,
            stage: stage,
            step: MutualFundStep.productDetail,
            identifiers: IntentStepCardIdentifiers(loading: "loading", card: "card")
        ) {
            Color.clear.frame(height: contentHeight)
        }
    }

    func size(of content: some View) -> CGSize {
        UIHostingController(rootView: content).sizeThatFits(in: CGSize(width: 343, height: 2_000))
    }
}
