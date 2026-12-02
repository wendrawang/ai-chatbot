//
//  MutualFundMetric.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Angka produk dengan labelnya dari BE apa adanya, mis. "YTM" 7,17 atau "Return 1 Tahun" 4,06. Nilai dalam persen.
public struct MutualFundMetric: Equatable, Sendable {
    public let label: String
    public let percent: Decimal

    public init(label: String, percent: Decimal) {
        self.label = label
        self.percent = percent
    }
}
