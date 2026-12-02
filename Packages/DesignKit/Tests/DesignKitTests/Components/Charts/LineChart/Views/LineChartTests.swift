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
/// berganti. Warna dari pemakai (mis. respons BE) menggantikan warna bawaan.
@MainActor
struct LineChartTests {
    @Test
    func heightDoesNotDependOnTheData() throws {
        try FontFace.registerFonts()
        let few = size(of: chart(values: [1, 2], labels: [1, 2]))
        let many = size(of: chart(values: Array(repeating: 1.5, count: 200), labels: [1, 1.25, 1.5, 1.75, 2]))
        #expect(few.height == many.height)
        #expect(few.height > CustomSizes.LineChart.height.scaledToArtwork)
    }

    @Test
    func colorsFromTheCallerChangeTheLook() throws {
        try FontFace.registerFonts()
        // Data dan label sama persis; yang berbeda hanya warna, jadi perbedaan gambar pasti dari warna.
        let standard = RenderedImage.png(of: chart(values: [1, 2], labels: [1, 2]), width: 343)
        try #require(standard != nil)
        let green = chart(
            values: [1, 2],
            labels: [1, 2],
            lineColor: Color(hex: "#25C36B"),
            fillColors: [Color(hex: "#C4EEDD"), Color(hex: "#FFFFFF")]
        )
        #expect(RenderedImage.png(of: green, width: 343) != standard)
    }
}

// MARK: - Helpers

private extension LineChartTests {
    func chart(
        values: [Double],
        labels: [Double],
        lineColor: Color? = nil,
        fillColors: [Color]? = nil
    ) -> some View {
        LineChart(
            values: values,
            range: 1...2,
            valueLabels: labels.map { LineChartValueLabel(value: $0, text: "\($0)") },
            pointLabels: [
                LineChartPointLabel(index: 0, text: "2 Jan"),
                LineChartPointLabel(index: values.count - 1, text: "1 Dec")
            ],
            lineColor: lineColor,
            fillColors: fillColors
        )
    }

    func size(of content: some View) -> CGSize {
        UIHostingController(rootView: content).sizeThatFits(in: CGSize(width: 343, height: 2_000))
    }
}
