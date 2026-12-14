//
//  MutualFundAccountContext.swift
//  TanyaAI
//
//  Created by Wendra on 11/12/26.
//

/// Data milik host dari respons daftar rekening sumber dana, mis. objek rekening utuh dari BE. Host membuat
/// struct/class sendiri yang conform ke protocol ini; package hanya menyimpannya per rekening lalu meneruskan milik
/// rekening terpilih ke `MutualFundService.prepare(_:detail:account:terms:)` tanpa membaca isinya.
public protocol MutualFundAccountContext {}
