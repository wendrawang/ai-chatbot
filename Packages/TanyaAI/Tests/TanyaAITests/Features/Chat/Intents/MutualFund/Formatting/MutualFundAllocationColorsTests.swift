//
//  MutualFundAllocationColorsTests.swift
//  TanyaAITests
//
//  Created by Wendra on 2/12/26.
//

import DesignKit
import Foundation
import SwiftUI
import Testing

@testable import TanyaAI

/// Alokasi BE menjadi segmen bar: bobot dan persen apa adanya, warna BE bila ada, palet bila tidak.
@MainActor
struct MutualFundAllocationColorsTests {
    private let colors = DefaultColorConstants()
    private let locale = Locale(identifier: "id_ID")

    @Test
    func segmentsKeepTheBackendOrderAndPercent() {
        let segments = MutualFundAllocationColors.segments(allocations, colors: colors, locale: locale)

        #expect(segments.map(\.label) == ["Kas", "Obligasi", "Saham", "Lainnya"])
        #expect(segments.map(\.valueText) == ["5,11%", "94,89%", "0,00%", "0,00%"])
        #expect(abs(segments[1].weight - 94.89) < 0.000_1)
    }

    @Test
    func missingBackendColorFallsBackToThePalette() {
        let segments = MutualFundAllocationColors.segments(allocations, colors: colors, locale: locale)

        #expect(segments[0].color == colors.colorsTextBrand)
        #expect(segments[1].color == Color(hex: "#25C36B", fallback: colors.colorsTextPrimaryDark))
        #expect(segments[2].color == colors.colorsTextSecondary)
        #expect(segments[3].color == colors.colorsTextBrand, "palet berulang")
        let palette = [colors.colorsTextBrand, colors.colorsTextPrimaryDark, colors.colorsTextSecondary]
        #expect(Set(palette).count == palette.count, "warna palet harus bisa dibedakan")
    }
}

// MARK: - Helpers

private extension MutualFundAllocationColorsTests {
    var allocations: [MutualFundAllocation] {
        [
            MutualFundAllocation(label: "Kas", percent: 5.11),
            MutualFundAllocation(label: "Obligasi", percent: 94.89, color: "#25C36B"),
            MutualFundAllocation(label: "Saham", percent: 0),
            MutualFundAllocation(label: "Lainnya", percent: 0)
        ]
    }
}
