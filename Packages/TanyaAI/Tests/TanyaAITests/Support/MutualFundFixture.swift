//
//  MutualFundFixture.swift
//  TanyaAITests
//
//  Created by Wendra on 2/12/26.
//

import Foundation

@testable import TanyaAI

/// Data tiruan dengan nama fiktif: tujuh produk pasar uang (dua manajer, dua mata uang) dan satu produk saham.
enum MutualFundFixture {
    static let products: [MutualFundProduct] = [
        product(id: "alpha", name: "Dana Kas Alpha", manager: "Manajer A", nav: 1_370.52, annualReturn: 4.06),
        product(id: "bravo", name: "Dana Kas Bravo", manager: "Manajer B", nav: 1_942.82, annualReturn: 3.83),
        product(id: "charlie", name: "Dana Kas Charlie", manager: "Manajer A", nav: 1_431.27, annualReturn: 3.14),
        product(id: "delta", name: "Dana Kas Delta", manager: "Manajer B", nav: 2_645.68, annualReturn: 3.64),
        product(id: "echo", name: "Dana Kas Echo", manager: "Manajer A", nav: 1_100, annualReturn: 2.5),
        product(id: "foxtrot", name: "Dana Kas Foxtrot", manager: "Manajer B", nav: 1_200, annualReturn: -0.5),
        product(id: "golf", name: "Dana Dolar Golf", manager: "Manajer A", currency: "USD", nav: 1.05, annualReturn: 1),
        product(
            id: "hotel",
            name: "Saham Hotel",
            manager: "Manajer C",
            category: .equity,
            nav: 3_000,
            annualReturn: 12
        )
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
        manager: String,
        category: MutualFundCategory = .moneyMarket,
        currency: String = "IDR",
        nav: Decimal,
        annualReturn: Decimal,
        managedAssets: Decimal = 1_000
    ) -> MutualFundProduct {
        MutualFundProduct(
            id: id,
            name: name,
            logoURL: nil,
            category: category,
            manager: manager,
            currency: currency,
            netAssetValue: nav,
            riskLevel: "Rendah",
            annualReturn: annualReturn,
            managedAssets: managedAssets
        )
    }
}
