//
//  MutualFundChart.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Grafik NAB satu periode. Perubahan dikirim BE supaya pembulatannya sama dengan halaman detail existing.
public struct MutualFundChart: Equatable, Sendable {
    /// Urut tanggal naik.
    public let points: [MutualFundChartPoint]
    /// Perubahan NAB selama periode dalam mata uang produk, mis. -186,36.
    public let change: Decimal
    /// Perubahan dalam persen, mis. -12,09.
    public let changePercent: Decimal

    public init(points: [MutualFundChartPoint], change: Decimal, changePercent: Decimal) {
        self.points = points
        self.change = change
        self.changePercent = changePercent
    }
}
