//
//  SandboxMutualFundAccountContext.swift
//  TanyaAISandboxApp
//
//  Created by Wendra on 11/12/26.
//

import TanyaAI

/// Contoh data host dari respons daftar rekening sumber dana. Di host, simpan objek rekening BE utuh di sini supaya
/// `prepare` menerimanya lalu meneruskannya lewat `MutualFundPreparation` ke `validatePurchase` dan `submit`.
struct SandboxMutualFundAccountContext: MutualFundAccountContext {
    let sourceAccount: MutualFundAccount
}
