//
//  MutualFundPreparedPurchase.swift
//  TanyaAI
//
//  Created by Wendra on 9/12/26.
//

/// Pembelian yang lolos pemeriksaan host beserta hasilnya. Setelah validasi lolos, `preparation` diganti hasil validasi
/// dan hanya pasangan itu yang dikirim bersama PIN.
struct MutualFundPreparedPurchase {
    let request: MutualFundPurchaseRequest
    var preparation: any MutualFundPreparation
    /// Tips yang menunggu persetujuan nasabah; nil = tanpa tips.
    let tips: String?
    /// True setelah `validatePurchase` lolos: PIN boleh dibuka.
    var isValidated = false
}
