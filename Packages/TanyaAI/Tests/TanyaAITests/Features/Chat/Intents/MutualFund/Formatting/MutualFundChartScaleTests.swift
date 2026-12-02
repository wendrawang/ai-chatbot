//
//  MutualFundChartScaleTests.swift
//  TanyaAITests
//
//  Created by Wendra on 2/12/26.
//

import Foundation
import Testing

@testable import TanyaAI

/// Rentang sumbu Y mengikuti `labelY` BE, bukan nilai titik; tanpa label yang cukup, garis tetap tergambar dari titik.
struct MutualFundChartScaleTests {
    @Test
    func rangeFollowsTheBackendLabels() {
        let scale = MutualFundChartScale(chart: MutualFundFixture.chart)
        #expect(scale.range == 1_300...1_400)
        let expected = [1_322.43, 1_333.66, 1_370.52]
        #expect(zip(scale.values, expected).allSatisfy { abs($0 - $1) < 0.001 })
    }

    @Test
    func withoutEnoughLabelsTheRangeFollowsThePoints() {
        let chart = MutualFundChart(
            points: MutualFundFixture.chart.points,
            axisLabels: [MutualFundAxisLabel(value: 1_300, text: "1.300")],
            lineColor: String(),
            gradientColors: []
        )
        let scale = MutualFundChartScale(chart: chart)
        #expect(scale.range.lowerBound == scale.values.min())
        #expect(scale.range.upperBound == scale.values.max())
    }

    @Test
    func emptyChartHasAZeroRange() {
        let chart = MutualFundChart(points: [], axisLabels: [], lineColor: String(), gradientColors: [])
        let scale = MutualFundChartScale(chart: chart)
        #expect(scale.values.isEmpty)
        #expect(scale.range == 0...0)
    }
}
