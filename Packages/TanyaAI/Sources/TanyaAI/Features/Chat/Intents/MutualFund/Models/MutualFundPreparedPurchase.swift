//
//  MutualFundPreparedPurchase.swift
//  TanyaAI
//
//  Created by Wendra on 9/12/26.
//

/// Pembelian yang lolos pemeriksaan host beserta hasil pemeriksaannya; hanya pasangan ini yang dikirim bersama PIN.
struct MutualFundPreparedPurchase {
    let request: MutualFundPurchaseRequest
    let preparation: any MutualFundPreparation
}
