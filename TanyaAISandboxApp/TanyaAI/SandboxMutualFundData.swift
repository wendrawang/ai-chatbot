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

    /// Gelombang turun-naik yang berakhir di NAB produk, berbentuk seperti respons chart BE: label X hanya di titik
    /// pertama dan terakhir (bulan bahasa Inggris seperti BE), lima `labelY` bulat, dan warna hijau/merah sesuai arah.
    static func chart(productID: String, period: MutualFundPeriod) -> MutualFundChart {
        let phase = Double(MutualFundPeriod.allCases.firstIndex(of: period) ?? 0)
        let start = Date().addingTimeInterval(-day * Double(pointCount))
        let latest = NSDecimalNumber(decimal: detail(productID: productID).netAssetValue).doubleValue
        // Periode ganjil naik, genap turun, supaya warna hijau dan merah dari "BE" sama-sama terlihat.
        let drift: Double = Int(phase) % 2 == 0 ? -2 : 4
        let waves = (0..<pointCount).map { sin(Double($0) / 4 + phase) * latest / 25 + Double($0) * drift }
        let offset = latest - (waves.last ?? .zero)
        let values = waves.map { ((($0 + offset) * 100).rounded()) / 100 }
        let points = values.enumerated().map { index, value in
            MutualFundChartPoint(
                date: start.addingTimeInterval(day * Double(index)),
                value: Decimal(value),
                label: index == 0 || index == pointCount - 1
                    ? axisDateFormatter.string(from: start.addingTimeInterval(day * Double(index)))
                    : ""
            )
        }
        let isRising = (values.last ?? .zero) >= (values.first ?? .zero)
        return MutualFundChart(
            points: points,
            axisLabels: axisLabels(for: values),
            lineColor: isRising ? "#25C36B" : "#EA2F2A",
            gradientColors: isRising ? ["#C4EEDD", "#ffffff"] : ["#FFECEC", "#ffffff"]
        )
    }

    /// Lima label bulat kelipatan 25 yang mencakup semua nilai, seperti `labelY` BE ("1.300" ... "1.400").
    private static func axisLabels(for values: [Double]) -> [MutualFundAxisLabel] {
        let lower = ((values.min() ?? .zero) / 25).rounded(.down) * 25
        let upper = ((values.max() ?? .zero) / 25).rounded(.up) * 25
        let step = (((upper - lower) / 4) / 25).rounded(.up) * 25
        return (0...4).map { index in
            let value = lower + step * Double(index)
            return MutualFundAxisLabel(
                value: Decimal(value), text: axisNumberFormatter.string(from: value as NSNumber) ?? "")
        }
    }

    private static let axisDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.locale = Locale(identifier: "en_US_POSIX")
        formatter.dateFormat = "d MMM"
        return formatter
    }()

    private static let axisNumberFormatter: NumberFormatter = {
        let formatter = NumberFormatter()
        formatter.locale = Locale(identifier: "id_ID")
        formatter.numberStyle = .decimal
        formatter.maximumFractionDigits = 0
        return formatter
    }()
}
