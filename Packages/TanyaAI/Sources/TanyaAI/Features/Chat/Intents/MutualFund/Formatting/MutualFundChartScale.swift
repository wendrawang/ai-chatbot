//
//  MutualFundChartScale.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Angka grafik untuk `LineChart`: nilai titik dan rentang sumbu Y dari `labelY` BE (terkecil sampai terbesar). Bila
/// label kurang dari dua, rentang memakai nilai titik terkecil dan terbesar supaya garis tetap tergambar.
struct MutualFundChartScale: Equatable {
    let values: [Double]
    let range: ClosedRange<Double>

    init(chart: MutualFundChart) {
        values = chart.points.map { Self.double($0.value) }
        let labels = chart.axisLabels.map { Self.double($0.value) }
        let bounds = labels.dropFirst().isEmpty ? values : labels
        let lower = bounds.min() ?? .zero
        range = lower...max(bounds.max() ?? .zero, lower)
    }

    static func double(_ value: Decimal) -> Double {
        NSDecimalNumber(decimal: value).doubleValue
    }
}
