//
//  SandboxMutualFundPreparation.swift
//  TanyaAISandboxApp
//
//  Created by Wendra on 9/12/26.
//

import TanyaAI

/// Contoh hasil pemeriksaan sebelum PIN yang dibutuhkan service PIN dan ACK. Di host, simpan respons semua service
/// Konfirmasi (dan bagian detail produk serta rekening sumber dana yang masih dibutuhkan) di sini.
struct SandboxMutualFundPreparation: MutualFundPreparation {
    let referenceID: String
    /// Rekening dari `prepare`, ikut ke `validatePurchase` dan `submit` tanpa diminta ulang.
    let account: SandboxMutualFundAccountContext
}
