//
//  MutualFundChartKey.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

/// Kunci cache grafik: satu produk, satu periode.
struct MutualFundChartKey: Hashable {
    let productID: String
    let period: MutualFundPeriod
}
