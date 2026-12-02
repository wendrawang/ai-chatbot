//
//  MutualFundProduct.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Satu produk di daftar lengkap. Field urut dan filter ikut dibawa supaya urut/filter berjalan di app tanpa request
/// baru. Angka berupa nilai, bukan teks; format tampilan milik TanyaAI.
public struct MutualFundProduct: Identifiable, Equatable, Sendable {
    public let id: String
    public let name: String
    /// Logo manajer investasi; nil = lingkaran abu-abu.
    public let logoURL: URL?
    public let category: MutualFundCategory
    /// Nama manajer investasi, juga pilihan filter.
    public let manager: String
    /// Kode mata uang dari BE, mis. "IDR"; juga pilihan filter.
    public let currency: String
    /// NAB per unit.
    public let netAssetValue: Decimal
    /// Label risiko produk dari BE, mis. "Rendah"; ditampilkan apa adanya.
    public let riskLevel: String
    /// Return 1 tahun dalam persen, mis. 4,06.
    public let annualReturn: Decimal
    /// Total dana kelolaan dalam mata uang produk.
    public let managedAssets: Decimal

    public init(
        id: String,
        name: String,
        logoURL: URL?,
        category: MutualFundCategory,
        manager: String,
        currency: String,
        netAssetValue: Decimal,
        riskLevel: String,
        annualReturn: Decimal,
        managedAssets: Decimal
    ) {
        self.id = id
        self.name = name
        self.logoURL = logoURL
        self.category = category
        self.manager = manager
        self.currency = currency
        self.netAssetValue = netAssetValue
        self.riskLevel = riskLevel
        self.annualReturn = annualReturn
        self.managedAssets = managedAssets
    }
}
