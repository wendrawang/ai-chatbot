//
//  MutualFundTermsContext.swift
//  TanyaAI
//
//  Created by Wendra on 11/12/26.
//

/// Data milik host dari respons syarat & ketentuan, mis. objek S&K BE yang wajib ikut ke ACK. Host membuat
/// struct/class sendiri yang conform ke protocol ini; package hanya menyimpan milik S&K yang disetujui lalu
/// meneruskannya ke `MutualFundService.prepare(_:detail:account:terms:)` tanpa membaca isinya.
public protocol MutualFundTermsContext {}
