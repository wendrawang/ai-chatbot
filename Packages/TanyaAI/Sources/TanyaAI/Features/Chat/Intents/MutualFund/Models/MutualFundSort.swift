//
//  MutualFundSort.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Urutan daftar produk. Nama naik (A–Z); angka dari yang terbesar. Nilai sama diurutkan menurut nama.
enum MutualFundSort: String, CaseIterable {
    case name
    case annualReturn
    case netAssetValue
    case managedAssets

    func ordered(_ products: [MutualFundProduct]) -> [MutualFundProduct] {
        products.sorted { first, second in
            guard let firstValue = value(of: first), let secondValue = value(of: second), firstValue != secondValue
            else { return first.name.localizedStandardCompare(second.name) == .orderedAscending }
            return firstValue > secondValue
        }
    }
}

// MARK: - Helpers

private extension MutualFundSort {
    /// Nil = urut menurut nama.
    func value(of product: MutualFundProduct) -> Decimal? {
        switch self {
        case .name:
            return nil
        case .annualReturn:
            return product.annualReturn
        case .netAssetValue:
            return product.netAssetValue
        case .managedAssets:
            return product.managedAssets
        }
    }
}
