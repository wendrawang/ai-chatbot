//
//  MutualFundChartPoint.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Satu titik grafik: tanggal (sumbu X) dan NAB per unit (sumbu Y).
public struct MutualFundChartPoint: Equatable, Sendable {
    public let date: Date
    public let value: Decimal

    public init(date: Date, value: Decimal) {
        self.date = date
        self.value = value
    }
}
