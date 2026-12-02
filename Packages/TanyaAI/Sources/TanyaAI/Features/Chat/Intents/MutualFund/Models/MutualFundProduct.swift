//
//  MutualFundProduct.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Satu produk di daftar lengkap, dipetakan host dari respons BE. Angka berupa nilai, bukan teks; format tampilan milik
/// TanyaAI.
public struct MutualFundProduct: Identifiable, Equatable, Sendable {
    public let id: String
    public let name: String
    /// Logo di kepala langkah detail; nil = lingkaran abu-abu.
    public let logoURL: URL?
    public let category: MutualFundCategory
    /// Kode mata uang dari BE, mis. "IDR"; juga pilihan mata uang.
    public let currency: String
    /// NAB per unit.
    public let netAssetValue: Decimal
    /// Angka unggulan di baris produk, mis. "YTM" 7,17%; label dan nilainya dari BE.
    public let highlight: MutualFundMetric

    public init(
        id: String,
        name: String,
        logoURL: URL?,
        category: MutualFundCategory,
        currency: String,
        netAssetValue: Decimal,
        highlight: MutualFundMetric
    ) {
        self.id = id
        self.name = name
        self.logoURL = logoURL
        self.category = category
        self.currency = currency
        self.netAssetValue = netAssetValue
        self.highlight = highlight
    }
}
