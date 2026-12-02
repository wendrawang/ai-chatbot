//
//  LineChartTests.swift
//  DesignKitTests
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI
import Testing
import UIKit

@testable import DesignKit

/// Tinggi tetap dari desain, tidak bergantung pada jumlah label atau titik, supaya kartu tidak melompat saat periode
/// berganti.
@MainActor
struct LineChartTests {
    @Test
    func heightDoesNotDependOnTheData() throws {
        try FontFace.registerFonts()
        let few = size(of: chart(values: [1, 2], labels: ["2", "1"]))
        let many = size(
            of: chart(values: Array(repeating: 1.5, count: 200), labels: ["2", "1,75", "1,5", "1,25", "1"])
        )
        #expect(few.height == many.height)
        #expect(few.height > CustomSizes.LineChart.height.scaledToArtwork)
    }
}

// MARK: - Helpers

private extension LineChartTests {
    func chart(values: [Double], labels: [String]) -> some View {
        LineChart(values: values, range: 1...2, yLabels: labels, startLabel: "2 Jan", endLabel: "1 Des")
    }

    func size(of content: some View) -> CGSize {
        UIHostingController(rootView: content).sizeThatFits(in: CGSize(width: 343, height: 2_000))
    }
}
