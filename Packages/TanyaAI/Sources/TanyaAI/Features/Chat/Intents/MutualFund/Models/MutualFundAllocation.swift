//
//  MutualFundAllocation.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Satu bagian alokasi aset, mis. "Saham" 94,89%. `color` hex dari BE bila ada; nil = warna bawaan sesuai urutan.
public struct MutualFundAllocation: Equatable, Sendable {
    public let label: String
    public let percent: Decimal
    public let color: String?

    public init(label: String, percent: Decimal, color: String? = nil) {
        self.label = label
        self.percent = percent
        self.color = color
    }
}
