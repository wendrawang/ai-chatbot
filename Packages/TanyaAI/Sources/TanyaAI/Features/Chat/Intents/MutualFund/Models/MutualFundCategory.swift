//
//  MutualFundCategory.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

/// Jenis reksa dana di langkah pilih produk. Urutan case = urutan pilihan di bottom sheet. Host memetakan kode BE ke
/// sini.
public enum MutualFundCategory: CaseIterable, Sendable {
    case moneyMarket
    case fixedIncome
    case balanced
    case equity
}
