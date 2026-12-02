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
    /// Nama jenis dari BE apa adanya, mis. "Pasar Uang"; daftar jenis dikelompokkan dari field ini.
    public let category: String
    /// Kode mata uang dari BE, mis. "IDR"; juga pilihan mata uang.
    public let currency: String
    /// NAB per unit.
    public let netAssetValue: Decimal
    /// Angka unggulan di baris produk, mis. "YTM" 7,17%; label dan nilainya dari BE.
    public let highlight: MutualFundMetric
    /// Label risiko produk dari BE apa adanya, mis. "Tinggi".
    public let riskLabel: String
    /// Field BE: risiko produk lebih tinggi dari profil risiko nasabah. Jenis yang punya produk seperti ini
    /// menampilkan peringatan; langkah pembelian menulis "Tidak Sesuai".
    public let isAboveRiskProfile: Bool

    public init(
        id: String,
        name: String,
        logoURL: URL?,
        category: String,
        currency: String,
        netAssetValue: Decimal,
        highlight: MutualFundMetric,
        riskLabel: String,
        isAboveRiskProfile: Bool
    ) {
        self.id = id
        self.name = name
        self.logoURL = logoURL
        self.category = category
        self.currency = currency
        self.netAssetValue = netAssetValue
        self.highlight = highlight
        self.riskLabel = riskLabel
        self.isAboveRiskProfile = isAboveRiskProfile
    }
}
