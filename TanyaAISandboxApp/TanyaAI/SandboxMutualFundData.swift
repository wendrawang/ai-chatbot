//
//  SandboxMutualFundData.swift
//  TanyaAISandboxApp
//
//  Created by Wendra on 2/12/26.
//

import Foundation
import TanyaAI

/// Data dummy `--mutual-fund-demo` dengan nama produk dan manajer investasi fiktif (repo publik): pasar uang 7 produk,
/// pendapatan tetap 4, campuran 3, saham 21. Bukan respons service BE.
enum SandboxMutualFundData {
    static let riskProfile = MutualFundRiskProfile(name: "Moderat")
    private static let managers = ["Manajer Aster", "Manajer Bakung", "Manajer Cempaka", "Manajer Dahlia"]
    private static let groups = [
        SandboxMutualFundGroup(category: .moneyMarket, prefix: "Dana Kas", count: 7, basePrice: 1_300),
        SandboxMutualFundGroup(category: .fixedIncome, prefix: "Obligasi", count: 4, basePrice: 1_800),
        SandboxMutualFundGroup(category: .balanced, prefix: "Campuran", count: 3, basePrice: 2_400),
        SandboxMutualFundGroup(category: .equity, prefix: "Saham", count: 21, basePrice: 3_100)
    ]
    private static let day: TimeInterval = 86_400
    private static let pointCount = 30

    static var products: [MutualFundProduct] {
        groups.flatMap { group in
            (1...group.count).map { index in
                MutualFundProduct(
                    id: "\(group.prefix)-\(index)",
                    name: "\(group.prefix) Nusa \(index)",
                    logoURL: nil,
                    category: group.category,
                    manager: managers[index % managers.count],
                    currency: index % 5 == 0 ? "USD" : "IDR",
                    netAssetValue: group.basePrice + Decimal(index * 37) + Decimal(index) / 100,
                    riskLevel: group.category == .equity ? "Tinggi" : "Rendah",
                    annualReturn: Decimal(index * 37 % 90 - 15) / 10,
                    managedAssets: Decimal(index * 1_250_000_000_000)
                )
            }
        }
    }

    static func detail(productID: String) -> MutualFundDetail {
        let product = products.first { $0.id == productID }
        return MutualFundDetail(
            productID: productID,
            netAssetValue: product?.netAssetValue ?? 1_000,
            valuationDate: Date(),
            riskLevel: "Rendah - Menengah",
            managedAssets: product?.managedAssets ?? 1_000_000_000,
            purchaseType: "Sekaligus / Berjangka",
            documents: [
                MutualFundDocument(id: "prospectus", title: "Prospektus", url: SandboxOptions.mutualFundDocumentURL),
                MutualFundDocument(
                    id: "fact-sheet", title: "Fund Fact Sheet", url: SandboxOptions.mutualFundDocumentURL)
            ]
        )
    }

    /// Gelombang turun-naik; periode berbeda memakai fase berbeda supaya grafik terlihat berganti.
    static func chart(period: MutualFundPeriod) -> MutualFundChart {
        let phase = Double(MutualFundPeriod.allCases.firstIndex(of: period) ?? 0)
        let start = Date().addingTimeInterval(-day * Double(pointCount))
        let points = (0..<pointCount).map { index in
            let wave = sin(Double(index) / 4 + phase) * 60 - Double(index) * 2
            return MutualFundChartPoint(
                date: start.addingTimeInterval(day * Double(index)),
                value: Decimal(1_450 + wave)
            )
        }
        let first = points.first?.value ?? .zero
        let last = points.last?.value ?? .zero
        let change = last - first
        return MutualFundChart(
            points: points,
            change: change,
            changePercent: first == .zero ? .zero : change / first * 100
        )
    }
}
