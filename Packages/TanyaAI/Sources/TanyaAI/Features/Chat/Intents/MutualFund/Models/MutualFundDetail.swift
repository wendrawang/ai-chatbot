//
//  MutualFundDetail.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Informasi produk untuk langkah kedua, dipetakan host dari API detail.
public struct MutualFundDetail: Equatable, Sendable {
    public let productID: String
    /// Profil risiko produk dari BE apa adanya, mis. "Agresif".
    public let riskLevel: String
    /// Total dana kelolaan dalam mata uang produk.
    public let managedAssets: Decimal
    public let minimumPurchase: Decimal
    public let minimumRedemption: Decimal
    /// Komposisi aset sesuai urutan BE.
    public let allocations: [MutualFundAllocation]
    /// Prospektus, fund fact sheet, dan dokumen lain sesuai urutan BE.
    public let documents: [MutualFundDocument]

    public init(
        productID: String,
        riskLevel: String,
        managedAssets: Decimal,
        minimumPurchase: Decimal,
        minimumRedemption: Decimal,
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
