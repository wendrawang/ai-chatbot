//
//  MutualFundChartPoint.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Satu titik grafik dari respons BE: `xAxis.value` (epoch ms) sebagai tanggal, `yAxis.value` sebagai NAB, dan
/// `xAxis.label` apa adanya (kosong = tanpa label di bawah titik ini).
public struct MutualFundChartPoint: Equatable, Sendable {
    public let date: Date
    public let value: Decimal
    public let label: String

    public init(date: Date, value: Decimal, label: String) {
        self.date = date
        self.value = value
        self.label = label
    }
}
