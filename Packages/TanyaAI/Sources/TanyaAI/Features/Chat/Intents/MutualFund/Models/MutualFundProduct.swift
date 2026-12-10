//
//  MutualFundProduct.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Satu produk di daftar lengkap, dipetakan host dari respons BE. Angka berupa nilai `Double` dari BE apa adanya, bukan
/// teks; format tampilan milik TanyaAI.
public struct MutualFundProduct: Identifiable, Equatable, Sendable {
    /// Product code dari BE; dipakai untuk detail, S&K, dan request pembelian (`productID`).
    public let id: String
    public let name: String
    /// URL logo dari BE apa adanya; nil, kosong, atau tidak valid = inisial nama produk.
    public let logoURL: String?
    /// Nama jenis dari BE apa adanya, mis. "Pasar Uang"; daftar jenis dikelompokkan dari field ini.
    public let category: String
    /// Kode mata uang dari BE, mis. "IDR"; juga pilihan mata uang.
    public let currency: String
    /// NAB per unit.
    public let netAssetValue: Double
    /// Angka unggulan di baris produk, mis. "YTM" 7,17%; label dan nilainya dari BE.
    public let highlight: MutualFundMetric
    /// Field BE: risiko produk lebih tinggi dari profil risiko nasabah. Jenis yang punya produk seperti ini
    /// menampilkan peringatan; kepala langkah pembelian menulis "Sesuai" atau "Tidak Sesuai" dari field ini.
    public let isAboveRiskProfile: Bool

    public init(
        id: String,
        name: String,
        logoURL: String?,
        category: String,
        currency: String,
        netAssetValue: Double,
        highlight: MutualFundMetric,
        isAboveRiskProfile: Bool
    ) {
        self.id = id
        self.name = name
        self.logoURL = logoURL
        self.category = category
        self.currency = currency
        self.netAssetValue = netAssetValue
        self.highlight = highlight
        self.isAboveRiskProfile = isAboveRiskProfile
    }
}
