//
//  StepCardTests.swift
//  DesignKitTests
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI
import Testing
import UIKit

@testable import DesignKit

/// Kartu selebar wadah dan memanjang atau memendek mengikuti isi langkah.
@MainActor
struct StepCardTests {
    @Test
    func cardFillsTheWidthAndFollowsItsContent() throws {
        try FontFace.registerFonts()
        let short = size(of: card(contentHeight: 40))
        let long = size(of: card(contentHeight: 400))
        #expect(short.width == 343)
        #expect(long.width == 343)
        #expect(abs(long.height - short.height - 360) < 1)
    }
}

// MARK: - Helpers

private extension StepCardTests {
    func card(contentHeight: CGFloat) -> some View {
        StepCard(
            title: "Pembelian Reksadana",
            subtitle: "Silakan mengisi detail transaksi dengan benar.",
            current: 1,
            total: 5,
            stepDescription: "Langkah 1 dari 5"
        ) {
            Color.clear.frame(height: contentHeight)
        }
    }

    func size(of content: some View) -> CGSize {
        UIHostingController(rootView: content).sizeThatFits(in: CGSize(width: 343, height: 2_000))
    }
}
