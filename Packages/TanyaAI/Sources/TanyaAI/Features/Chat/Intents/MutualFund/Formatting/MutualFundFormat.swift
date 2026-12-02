//
//  MutualFundFormat.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Format angka dan tanggal kartu reksa dana mengikuti bahasa fitur: "IDR 1.370,52", "+4,06%", "IDR 8,8 T", "2 Jan".
/// Kode mata uang dari BE ditulis apa adanya di depan angka, seperti halaman existing.
@MainActor
enum MutualFundFormat {
    private static let fractionDigits = 2
    private static let compactFractionDigits = 0...1
    private static let axisFractionDigits = 0...2
    private static let percentScale: Decimal = 100
    private static let axisDatePattern = "d MMM"
    private static let axisDateFormatter: DateFormatter = {
        let formatter = DateFormatter()
        formatter.calendar = Calendar(identifier: .gregorian)
        formatter.dateFormat = axisDatePattern
        return formatter
    }()

    /// "IDR 1.370,52".
    static func price(_ value: Decimal, currency: String, locale: Locale) -> String {
        let number = value.formatted(.number.precision(.fractionLength(fractionDigits)).locale(locale))
        return "\(currency) \(number)"
    }

    /// "IDR 8,8 T" untuk dana kelolaan.
    static func compactPrice(_ value: Decimal, currency: String, locale: Locale) -> String {
        let style = Decimal.FormatStyle.number
            .notation(.compactName)
            .precision(.fractionLength(compactFractionDigits))
            .locale(locale)
        return "\(currency) \(value.formatted(style))"
    }

    /// Persen bertanda dari nilai persen (4,06 = "+4,06%").
    static func signedPercent(_ value: Decimal, locale: Locale) -> String {
        let style = Decimal.FormatStyle.Percent.percent
            .precision(.fractionLength(fractionDigits))
            .sign(strategy: .always())
            .locale(locale)
        return (value / percentScale).formatted(style)
    }

    /// Perubahan periode grafik: "-12,09% (IDR -186,36)".
    static func change(_ chart: MutualFundChart, currency: String, locale: Locale) -> String {
        let amount = chart.change.formatted(
            .number.precision(.fractionLength(fractionDigits)).sign(strategy: .always()).locale(locale)
        )
        return "\(signedPercent(chart.changePercent, locale: locale)) (\(currency) \(amount))"
    }

    /// Label sumbu Y.
    static func axisValue(_ value: Double, locale: Locale) -> String {
        value.formatted(.number.precision(.fractionLength(axisFractionDigits)).locale(locale))
    }

    /// Label sumbu X: "2 Jan"; nama bulan mengikuti bahasa fitur.
    static func axisDate(_ date: Date, locale: Locale) -> String {
        axisDateFormatter.locale = locale
        axisDateFormatter.timeZone = .current
        return axisDateFormatter.string(from: date)
    }
}
