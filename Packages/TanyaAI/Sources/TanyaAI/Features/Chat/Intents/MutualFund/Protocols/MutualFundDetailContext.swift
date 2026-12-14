//
//  MutualFundDetailContext.swift
//  TanyaAI
//
//  Created by Wendra on 9/12/26.
//

/// Data milik host dari respons detail produk (langkah 2) yang dibutuhkan service pemeriksaan sebelum PIN. Host
/// membuat struct/class sendiri yang conform ke protocol ini; package hanya menyimpannya per produk lalu meneruskannya
/// ke `MutualFundService.prepare(_:detail:account:terms:)` tanpa membaca isinya, jadi ukuran dan nama field BE bebas.
public protocol MutualFundDetailContext {}
