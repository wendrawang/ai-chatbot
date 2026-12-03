//
//  MutualFundFormat.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Format angka kartu reksa dana mengikuti bahasa fitur: "IDR 1.370,52", "YTM ↗ 4,06%". Dana kelolaan tidak diformat
/// di sini karena teksnya sudah siap tampil dari BE.
/// Kode mata uang dari BE ditulis apa adanya di depan angka, seperti halaman existing.
@MainActor
enum MutualFundFormat {
    private static let fractionDigits = 2
    private static let initialsCount = 2

    /// "IDR 1.370,52".
    static func price(_ value: Double, currency: String, locale: Locale) -> String {
        let number = value.formatted(.number.precision(.fractionLength(fractionDigits)).locale(locale))
        return "\(currency) \(number)"
    }

    /// Angka unggulan baris produk dengan label BE dan panah arah: "YTM ↗ 7,17%", "Return 1 Tahun ↘ 0,50%".
    static func metric(_ metric: MutualFundMetric, locale: Locale) -> String {
        // U+FE0E meminta glyph teks; tanpanya iOS menggambar panah sebagai emoji kotak biru.
        let arrow = metric.percent < .zero ? "↘\u{FE0E}" : "↗\u{FE0E}"
        let style = FloatingPointFormatStyle<Double>.Percent.percent
            .precision(.fractionLength(fractionDigits))
            .locale(locale)
        let percent = (abs(metric.percent) / MutualFundRules.percentScale).formatted(style)
        return "\(metric.label) \(arrow) \(percent)"
    }

    /// Persen tanpa tanda dari nilai persen (94,89 = "94,89%"), mis. alokasi aset.
    static func percent(_ value: Double, locale: Locale) -> String {
        let style = FloatingPointFormatStyle<Double>.Percent.percent
            .precision(.fractionLength(fractionDigits))
            .locale(locale)
        return (value / MutualFundRules.percentScale).formatted(style)
    }

    /// Huruf awal dua kata pertama, huruf besar: "Manulife Saham Andalan" = "MS".
    static func initials(of name: String) -> String {
        name.split(separator: " ").prefix(initialsCount).compactMap(\.first).map(String.init).joined().uppercased()
    }
}
