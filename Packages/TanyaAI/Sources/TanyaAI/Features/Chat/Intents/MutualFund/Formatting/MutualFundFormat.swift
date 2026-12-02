//
//  MutualFundFormat.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Format angka kartu reksa dana mengikuti bahasa fitur: "IDR 1.370,52", "+4,06%", "IDR 8,8 T". Label grafik tidak
/// diformat di sini karena teksnya dari BE.
/// Kode mata uang dari BE ditulis apa adanya di depan angka, seperti halaman existing.
@MainActor
enum MutualFundFormat {
    private static let fractionDigits = 2
    private static let compactFractionDigits = 0...1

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
        return (value / MutualFundRules.percentScale).formatted(style)
    }

    /// Angka unggulan baris produk dengan label BE dan panah arah: "YTM ↗ 7,17%", "Return 1 Tahun ↘ 0,50%".
    static func metric(_ metric: MutualFundMetric, locale: Locale) -> String {
        // U+FE0E meminta glyph teks; tanpanya iOS menggambar panah sebagai emoji kotak biru.
        let arrow = metric.percent < .zero ? "↘\u{FE0E}" : "↗\u{FE0E}"
        let style = Decimal.FormatStyle.Percent.percent.precision(.fractionLength(fractionDigits)).locale(locale)
        let percent = (abs(metric.percent) / MutualFundRules.percentScale).formatted(style)
        return "\(metric.label) \(arrow) \(percent)"
    }

    /// Perubahan periode grafik: "-12,09% (IDR -186,36)".
    static func change(_ change: Decimal, percent: Decimal, currency: String, locale: Locale) -> String {
        let amount = change.formatted(
            .number.precision(.fractionLength(fractionDigits)).sign(strategy: .always()).locale(locale)
        )
        return "\(signedPercent(percent, locale: locale)) (\(currency) \(amount))"
    }
}
