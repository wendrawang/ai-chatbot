//
//  MutualFundDetail.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Informasi produk untuk langkah kedua, dipetakan host dari API detail.
public struct MutualFundDetail: Equatable, Sendable {
    /// Product code produk ini.
    public let productID: String
    /// Profil risiko produk dari BE apa adanya, mis. "Agresif".
    public let riskLevel: String
    /// Total dana kelolaan dari BE yang sudah siap tampil, mis. "IDR 8,8 T"; ditampilkan apa adanya.
    public let managedAssets: String
    public let minimumPurchase: Double
    public let minimumRedemption: Double
    /// Komposisi aset sesuai urutan BE.
    public let allocations: [MutualFundAllocation]
    /// Prospektus, fund fact sheet, dan dokumen lain sesuai urutan BE.
    public let documents: [MutualFundDocument]

    public init(
        productID: String,
        riskLevel: String,
        managedAssets: String,
        minimumPurchase: Double,
        minimumRedemption: Double,
        allocations: [MutualFundAllocation],
        documents: [MutualFundDocument]
    ) {
        self.productID = productID
        self.riskLevel = riskLevel
        self.managedAssets = managedAssets
        self.minimumPurchase = minimumPurchase
        self.minimumRedemption = minimumRedemption
        self.allocations = allocations
        self.documents = documents
    }
}
