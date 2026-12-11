//
//  SandboxMutualFundTermsContext.swift
//  TanyaAISandboxApp
//
//  Created by Wendra on 11/12/26.
//

import TanyaAI

/// Contoh data host dari respons syarat & ketentuan. Di host, simpan objek S&K BE yang wajib dikirim ke ACK di sini
/// supaya `prepare` menerimanya lalu meneruskannya lewat `MutualFundPreparation` ke `submit`.
struct SandboxMutualFundTermsContext: MutualFundTermsContext {
    let termsID: String
}
