//
//  MutualFundDetail.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Detail produk untuk langkah kedua. Kartu hanya menampilkan ringkasan; isi lengkap (alokasi aset, info transaksi,
/// simulasi) ada di halaman host lewat `MutualFundService.openProductDetail(productID:)`.
public struct MutualFundDetail: Equatable, Sendable {
    public let productID: String
    /// NAB per unit terbaru dan tanggalnya.
    public let netAssetValue: Decimal
    public let valuationDate: Date
    /// Profil risiko produk dari BE, mis. "Rendah - Menengah".
    public let riskLevel: String
    public let managedAssets: Decimal
    /// Tipe pembelian dari BE apa adanya, mis. "Sekaligus / Berjangka".
    public let purchaseType: String
    /// Prospektus, fund fact sheet, dan dokumen lain sesuai urutan BE.
    public let documents: [MutualFundDocument]

    public init(
        productID: String,
        netAssetValue: Decimal,
        valuationDate: Date,
        riskLevel: String,
        managedAssets: Decimal,
        purchaseType: String,
        documents: [MutualFundDocument]
    ) {
        self.productID = productID
        self.netAssetValue = netAssetValue
        self.valuationDate = valuationDate
        self.riskLevel = riskLevel
        self.managedAssets = managedAssets
        self.purchaseType = purchaseType
        self.documents = documents
    }
}
