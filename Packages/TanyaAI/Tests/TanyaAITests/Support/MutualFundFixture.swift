//
//  MutualFundFixture.swift
//  TanyaAITests
//
//  Created by Wendra on 2/12/26.
//

import Foundation

@testable import TanyaAI

/// Data tiruan dengan nama fiktif: tujuh produk pasar uang (dua mata uang, urutan BE) dan satu produk saham.
enum MutualFundFixture {
    static let products: [MutualFundProduct] = [
        product(id: "alpha", name: "Dana Kas Alpha", nav: 1_370.52, percent: 4.06),
        product(id: "bravo", name: "Dana Kas Bravo", nav: 1_942.82, percent: 3.83),
        product(id: "charlie", name: "Dana Kas Charlie", nav: 1_431.27, percent: 3.14),
        product(id: "delta", name: "Dana Kas Delta", nav: 2_645.68, percent: 3.64),
        product(id: "echo", name: "Dana Kas Echo", nav: 1_100, percent: 2.5),
        product(id: "foxtrot", name: "Dana Kas Foxtrot", nav: 1_200, percent: -0.5),
        product(id: "golf", name: "Dana Dolar Golf", currency: "USD", nav: 1.05, percent: 1),
        product(id: "hotel", name: "Saham Hotel", category: .equity, nav: 3_000, percent: 12)
    ]

    /// Potongan bentuk respons chart BE: label X hanya di ujung, `labelY` bulat naik, warna dari BE.
    static let chart = MutualFundChart(
        points: [
            MutualFundChartPoint(date: Date(timeIntervalSince1970: 1_767_286_800), value: 1_322.43, label: "2 Jan"),
            MutualFundChartPoint(date: Date(timeIntervalSince1970: 1_780_333_200), value: 1_333.66, label: ""),
            MutualFundChartPoint(date: Date(timeIntervalSince1970: 1_796_058_000), value: 1_370.52, label: "1 Dec")
        ],
        axisLabels: ["1.300", "1.325", "1.350", "1.375", "1.400"].enumerated().map { index, text in
            MutualFundAxisLabel(value: Decimal(1_300 + index * 25), text: text)
        },
        lineColor: "#25C36B",
        gradientColors: ["#C4EEDD", "#ffffff"]
    )

    static func detail(productID: String) -> MutualFundDetail {
        MutualFundDetail(
            productID: productID,
            netAssetValue: 1_355.62,
            valuationDate: Date(timeIntervalSince1970: 1_796_083_200),
            riskLevel: "Rendah - Menengah",
            managedAssets: 8_800_000_000_000,
            purchaseType: "Sekaligus / Berjangka",
            documents: [
                MutualFundDocument(
                    id: "prospectus",
                    title: "Prospektus",
                    url: URL(fileURLWithPath: "/fixture/prospectus.pdf")
                )
            ]
        )
    }

    static func product(
        id: String,
        name: String,
        category: MutualFundCategory = .moneyMarket,
        currency: String = "IDR",
        nav: Decimal,
        percent: Decimal
    ) -> MutualFundProduct {
        MutualFundProduct(
            id: id,
            name: name,
            logoURL: nil,
            category: category,
            currency: currency,
            netAssetValue: nav,
            highlight: MutualFundMetric(label: "YTM", percent: percent)
        )
    }
}
