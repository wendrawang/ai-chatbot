//
//  MutualFundChartScaleTests.swift
//  TanyaAITests
//
//  Created by Wendra on 2/12/26.
//

import Foundation
import Testing

@testable import TanyaAI

/// Sumbu Y dari nilai terkecil sampai terbesar, label tersebar rata dari atas; nilai datar = satu label.
struct MutualFundChartScaleTests {
    @Test
    func ticksSpreadEvenlyFromTheTop() {
        let scale = MutualFundChartScale(points: points([1_300, 1_600, 1_450]))
        #expect(scale.range == 1_300...1_600)
        #expect(scale.ticks == [1_600, 1_525, 1_450, 1_375, 1_300])
        #expect(scale.values == [1_300, 1_600, 1_450])
    }

    @Test
    func flatChartHasOneTick() {
        let scale = MutualFundChartScale(points: points([1_000, 1_000]))
        #expect(scale.ticks == [1_000])
    }

    @Test
    func emptyChartHasNoTicks() {
        let scale = MutualFundChartScale(points: [])
        #expect(scale.ticks.isEmpty)
        #expect(scale.values.isEmpty)
    }
}

// MARK: - Helpers

private extension MutualFundChartScaleTests {
    func points(_ values: [Decimal]) -> [MutualFundChartPoint] {
        values.enumerated().map { index, value in
            MutualFundChartPoint(date: Date(timeIntervalSince1970: Double(index)), value: value)
        }
    }
}
