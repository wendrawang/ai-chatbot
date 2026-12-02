//
//  MutualFundChartChangeTests.swift
//  TanyaAITests
//
//  Created by Wendra on 2/12/26.
//

import Foundation
import Testing

@testable import TanyaAI

/// Respons chart BE tidak membawa perubahan periode, jadi dihitung dari titik pertama ke terakhir.
@MainActor
struct MutualFundChartChangeTests {
    @Test
    func changeRunsFromTheFirstToTheLastPoint() throws {
        let chart = MutualFundFixture.chart
        let change = try #require(chart.change)
        let percent = try #require(chart.changePercent)
        #expect(change == Decimal(string: "48.09"))
        let text = MutualFundFormat.change(
            change, percent: percent, currency: "IDR", locale: Locale(identifier: "id_ID"))
        #expect(text == "+3,64% (IDR +48,09)")
    }

    @Test
    func oneOrNoPointHasNoChange() {
        let single = MutualFundChart(
            points: [MutualFundChartPoint(date: Date(), value: 1_000, label: String())],
            axisLabels: [],
            lineColor: String(),
            gradientColors: []
        )
        #expect(single.change == nil)
        #expect(single.changePercent == nil)
    }
}
