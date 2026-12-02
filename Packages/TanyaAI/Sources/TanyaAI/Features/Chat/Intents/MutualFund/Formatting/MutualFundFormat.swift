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
    private static let initialsCount = 2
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

    /// Angka unggulan baris produk dengan label BE dan panah arah: "YTM ↗ 7,17%", "Return 1 Tahun ↘ 0,50%".
    static func metric(_ metric: MutualFundMetric, locale: Locale) -> String {
        // U+FE0E meminta glyph teks; tanpanya iOS menggambar panah sebagai emoji kotak biru.
        let arrow = metric.percent < .zero ? "↘\u{FE0E}" : "↗\u{FE0E}"
        let style = Decimal.FormatStyle.Percent.percent.precision(.fractionLength(fractionDigits)).locale(locale)
        let percent = (abs(metric.percent) / MutualFundRules.percentScale).formatted(style)
        return "\(metric.label) \(arrow) \(percent)"
    }

    /// Persen tanpa tanda dari nilai persen (94,89 = "94,89%"), mis. alokasi aset.
    static func percent(_ value: Decimal, locale: Locale) -> String {
        let style = Decimal.FormatStyle.Percent.percent.precision(.fractionLength(fractionDigits)).locale(locale)
        return (value / MutualFundRules.percentScale).formatted(style)
    }

    /// Nominal yang sedang diketik: angka saja ("88000000") menjadi "IDR 88.000.000"; kosong tetap kosong.
    static func amount(_ digits: String, currency: String, locale: Locale) -> String {
        guard let value = Decimal(string: digits) else { return String() }
        return "\(currency) \(value.formatted(.number.precision(.fractionLength(Int.zero)).locale(locale)))"
    }

    /// Huruf awal dua kata pertama, huruf besar: "Manulife Saham Andalan" = "MS".
    /// Angka nominal dari isi field. Bagian setelah pemisah desimal locale (mis. tempelan "IDR 100.000,00") bukan digit
    /// tambahan: pecahan nol dibuang, pecahan bukan nol ditolak (nil) karena nominal hanya bilangan bulat.
    static func amountDigits(from text: String, locale: Locale) -> String? {
        let parts = text.components(separatedBy: locale.decimalSeparator ?? String())
        let fraction = parts.dropFirst().joined().compactMap(\.wholeNumberValue)
        guard fraction.allSatisfy({ $0 == .zero }) else { return nil }
        return (parts.first ?? text).filter { $0.isASCII && $0.isNumber }
    }

    static func initials(of name: String) -> String {
        name.split(separator: " ").prefix(initialsCount).compactMap(\.first).map(String.init).joined().uppercased()
    }
}
