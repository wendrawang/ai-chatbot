//
//  SandboxMutualFundDetailContext.swift
//  TanyaAISandboxApp
//
//  Created by Wendra on 9/12/26.
//

import TanyaAI

/// Contoh data host dari respons detail produk yang dibutuhkan pemeriksaan sebelum PIN. Di host, simpan respons BE
/// apa adanya di sini.
struct SandboxMutualFundDetailContext: MutualFundDetailContext {
    let minimumPurchase: Double
}
