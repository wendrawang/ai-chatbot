//
//  StepProgressTests.swift
//  DesignKitTests
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI
import Testing
import UIKit

@testable import DesignKit

/// Bar terisi sesuai langkah; nilai di luar rentang tidak membuat bar melebihi wadah.
@MainActor
struct StepProgressTests {
    @Test(arguments: [(1, 5, 0.2), (5, 5, 1), (9, 5, 1), (-1, 5, 0), (1, 0, 0)])
    func barFillsTheCurrentStep(current: Int, total: Int, expected: Double) {
        let progress = StepProgress(title: "Judul", step: "Langkah", counter: "1/5", current: current, total: total)
        #expect(abs(progress.fraction - expected) < 0.001)
    }

    @Test
    func longTitleWrapsInsideTheWidth() throws {
        try FontFace.registerFonts()
        let short = size(of: StepProgress(title: "Form", step: "Langkah 1", counter: "1/5", current: 1, total: 5))
        let long = size(
            of: StepProgress(
                title: String(repeating: "Form pembelian reksa dana ", count: 4),
                step: "Langkah 1",
                counter: "1/5",
                current: 1,
                total: 5
            )
        )
        #expect(long.width <= 343)
        #expect(long.height > short.height)
    }
}

// MARK: - Helpers

private extension StepProgressTests {
    func size(of content: some View) -> CGSize {
        UIHostingController(rootView: content).sizeThatFits(in: CGSize(width: 343, height: 2_000))
    }
}
