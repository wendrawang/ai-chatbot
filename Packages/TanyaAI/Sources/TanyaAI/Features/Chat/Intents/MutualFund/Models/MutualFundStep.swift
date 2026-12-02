//
//  MutualFundStep.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

/// Langkah form pembelian. Nilai = nomor langkah di penanda langkah; nama langkah di `MutualFundStep+Copy`.
enum MutualFundStep: Int, IntentStep {
    case chooseProduct = 1
    case productDetail = 2
    case purchase = 3

    static let total = 3

    var number: Int { rawValue }
}
