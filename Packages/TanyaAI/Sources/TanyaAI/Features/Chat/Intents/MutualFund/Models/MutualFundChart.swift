//
//  MutualFundChart.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Grafik NAB satu periode, dipetakan host dari respons chart BE apa adanya: titik, `labelY`, `backgroundColor`, dan
/// `gradientColor`. Perubahan periode tidak ada di respons, jadi dihitung dari titik pertama dan terakhir
/// (`MutualFundChart+Change`).
public struct MutualFundChart: Equatable, Sendable {
    /// Urut tanggal naik, seperti `points` BE.
    public let points: [MutualFundChartPoint]
    /// `labelY` BE berurutan seperti di respons; batas terkecil dan terbesarnya menjadi rentang grafik.
    public let axisLabels: [MutualFundAxisLabel]
    /// `backgroundColor` BE, warna garis (mis. "#25C36B"). Hex tidak valid = warna bawaan.
    public let lineColor: String
    /// `gradientColor` BE, dari atas ke bawah area di bawah garis. Kosong = warna bawaan.
    public let gradientColors: [String]

    public init(
        points: [MutualFundChartPoint],
        axisLabels: [MutualFundAxisLabel],
        lineColor: String,
        gradientColors: [String]
    ) {
        self.points = points
        self.axisLabels = axisLabels
        self.lineColor = lineColor
        self.gradientColors = gradientColors
    }
}
