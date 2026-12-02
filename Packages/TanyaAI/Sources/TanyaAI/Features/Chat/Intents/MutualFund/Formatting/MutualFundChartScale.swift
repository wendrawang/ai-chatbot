//
//  MutualFundChartScale.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Rentang dan label sumbu Y grafik NAB: batas bawah dan atas = nilai terkecil dan terbesar, label tersebar rata dari
/// atas ke bawah. Semua nilai sama = satu label.
struct MutualFundChartScale: Equatable {
    let values: [Double]
    let range: ClosedRange<Double>
    /// Nilai label dari atas ke bawah.
    let ticks: [Double]

    init(points: [MutualFundChartPoint]) {
        let values = points.map { NSDecimalNumber(decimal: $0.value).doubleValue }
        let lower = values.min() ?? .zero
        let upper = values.max() ?? .zero
        self.values = values
        range = lower...upper
        let steps = Array(Int.zero..<MutualFundRules.chartTickCount)
        guard let lastStep = steps.last, lastStep > .zero, upper > lower else {
            ticks = values.isEmpty ? [] : [upper]
            return
        }
        ticks = steps.map { upper - (upper - lower) * Double($0) / Double(lastStep) }
    }
}
