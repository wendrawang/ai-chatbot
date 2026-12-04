//
//  StepIndicatorTests.swift
//  DesignKitTests
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI
import Testing
import UIKit

@testable import DesignKit

/// Satu penanda per langkah; langkah aktif dipotong ke rentang supaya data yang salah tidak menghilangkan lingkaran.
@MainActor
struct StepIndicatorTests {
    @Test(arguments: [(1, 5, 1), (3, 5, 3), (9, 5, 5), (0, 5, 1)])
    func activeStepStaysInRange(current: Int, total: Int, expected: Int) {
        let indicator = StepIndicator(current: current, total: total, accessibilityText: "Langkah")
        #expect(indicator.steps == [1, 2, 3, 4, 5])
        #expect(indicator.activeStep == expected)
    }

    @Test
    func noStepsWithoutATotal() {
        #expect(StepIndicator(current: 1, total: 0, accessibilityText: "Langkah").steps.isEmpty)
    }

    @Test
    func indicatorFillsTheWidth() throws {
        try FontFace.registerFonts()
        let indicator = StepIndicator(current: 1, total: 5, accessibilityText: "Langkah")
        let size = UIHostingController(rootView: indicator).sizeThatFits(in: CGSize(width: 343, height: 200))
        #expect(abs(size.width - 343) < 1)
        #expect(abs(size.height - CustomSizes.StepIndicator.active.scaledToArtwork) < 1)
    }
}
