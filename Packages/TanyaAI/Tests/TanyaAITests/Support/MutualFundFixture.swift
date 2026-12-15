//
//  MutualFundFixture.swift
//  TanyaAITests
//
//  Created by Wendra on 2/12/26.
//

import Foundation

@testable import TanyaAI

/// Data tiruan dengan nama fiktif: tujuh produk pasar uang (dua mata uang, urutan BE), satu produk saham di atas profil
/// risiko, dua rekening, S&K HTML, dan bukti transaksi.
enum MutualFundFixture {
    static let products: [MutualFundProduct] = [
        product(id: "alpha", name: "Dana Kas Alpha", nav: 1_370.52, percent: 4.06),
        product(id: "bravo", name: "Dana Kas Bravo", nav: 1_942.82, percent: 3.83),
        product(id: "charlie", name: "Dana Kas Charlie", nav: 1_431.27, percent: 3.14),
        product(id: "delta", name: "Dana Kas Delta", nav: 2_645.68, percent: 3.64),
        product(id: "echo", name: "Dana Kas Echo", nav: 1_100, percent: 2.5),
        product(id: "foxtrot", name: "Dana Kas Foxtrot", nav: 1_200, percent: -0.5),
        product(id: "golf", name: "Dana Dolar Golf", currency: "USD", nav: 1.05, percent: 1),
        product(id: "hotel", name: "Saham Hotel", category: "Saham", nav: 3_000, percent: 12, isAboveRiskProfile: true)
    ]

    static let accounts = [
        MutualFundAccount(id: "saving", title: "Tabungan Fiktif", subtitle: "1234"),
        MutualFundAccount(id: "current", title: "Giro Fiktif", subtitle: "5678")
    ]

    static let terms = "<p>Syarat fiktif</p>"

    /// Isi dokumen fiktif yang "diunduh" host.
    static let documentData = Data("%PDF-fiktif".utf8)

    static let prospectus = MutualFundDocument(
        id: "prospectus",
        title: "Prospektus",
        url: URL(fileURLWithPath: "/fixture/prospectus.pdf")
    )

    static let receipt = MutualFundReceipt(
        successID: "fund-1",
        transactionDate: Date(timeIntervalSince1970: 1_796_083_200)
    )

    static func detail(productID: String) -> MutualFundDetail {
        MutualFundDetail(
            productID: productID,
            riskLevel: "Rendah - Menengah",
            managedAssets: "IDR 8,8 T",
            minimumPurchase: 10_000,
            minimumRedemption: 100_000,
            allocations: [
                MutualFundAllocation(label: "Kas", percent: 5.11),
                MutualFundAllocation(label: "Obligasi", percent: 94.89, color: "#25C36B")
            ],
            documents: [prospectus]
        )
    }

    static func product(
        id: String,
        name: String,
        category: String = "Pasar Uang",
        currency: String = "IDR",
        nav: Double,
        percent: Double,
        isAboveRiskProfile: Bool = false
    ) -> MutualFundProduct {
        MutualFundProduct(
            id: id,
            name: name,
            logoURL: nil,
            category: category,
            currency: currency,
            netAssetValue: nav,
            highlight: MutualFundMetric(label: "YTM", percent: percent),
            isAboveRiskProfile: isAboveRiskProfile
        )
    }
}
