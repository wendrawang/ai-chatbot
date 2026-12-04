//
//  AmountFormat.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Aturan nominal `AmountField`: kode mata uang di depan, pemisah ribuan dan desimal mengikuti `locale` (Indonesia
/// "IDR 1.500,50", Inggris "IDR 1,500.50"), pecahan maksimal `maximumFractionDigits`. Di dalam, nominal disimpan
/// sebagai teks mentah berupa digit dengan titik desimal (mis. "1500.5"); teks tampil selalu dibentuk dari situ.
public struct AmountFormat: Equatable {
    public static let defaultFractionDigits = 2
    /// Batas digit bulat supaya angka tetap presisi dan muat di field.
    static let maximumIntegerDigits = 15
    static let groupSize = 3
    static let rawSeparator: Character = "."
    static let leadingZero: Character = "0"
    static let prefixSpacing = " "
    /// Satu karakter yang diketik dan dibaca sebagai pemisah desimal. Keyboard desimal mengikuti region perangkat,
    /// bukan bahasa app, jadi titik dan koma sama-sama diterima.
    static let typedSeparators: Set<String> = [".", ","]

    public let currency: String
    public let locale: Locale
    public let maximumFractionDigits: Int

    public init(currency: String, locale: Locale, maximumFractionDigits: Int = AmountFormat.defaultFractionDigits) {
        self.currency = currency
        self.locale = locale
        self.maximumFractionDigits = maximumFractionDigits
    }

    /// Teks tampil untuk nilai dari luar, mis. nilai awal atau reset; nil = kosong.
    public func text(for value: Decimal?) -> String {
        guard let value else { return String() }
        return display(raw: NSDecimalNumber(decimal: value).stringValue)
    }

    /// Nilai dari teks tampil; nil = kosong.
    public func value(of text: String) -> Decimal? {
        value(raw: raw(of: text))
    }
}

// MARK: - Raw text

extension AmountFormat {
    var decimalSeparator: String { locale.decimalSeparator ?? String(Self.rawSeparator) }
    var groupingSeparator: String { locale.groupingSeparator ?? String() }

    func raw(of text: String) -> String {
        String(text.compactMap(rawCharacter(_:)))
    }

    /// Digit tetap digit, pemisah desimal locale menjadi titik mentah, karakter lain (kode mata uang, pemisah ribuan)
    /// dibuang.
    func rawCharacter(_ character: Character) -> Character? {
        if character.isASCII, character.isNumber { return character }
        return String(character) == decimalSeparator ? Self.rawSeparator : nil
    }

    /// Isi yang diketik atau ditempel dalam bentuk mentah; nil = ditolak utuh. Satu titik atau koma = pemisah desimal.
    func rawInsert(_ replacement: String) -> String? {
        if Self.typedSeparators.contains(replacement) { return String(Self.rawSeparator) }
        return pastedRaw(replacement)
    }

    /// Tempelan dibaca dengan format bahasa (mis. "IDR 100.000,00" pada bahasa Indonesia): kode mata uang di depan
    /// boleh, sisanya hanya digit, pemisah ribuan dengan kelompok tiga digit, dan satu pemisah desimal. Tanda negatif,
    /// huruf lain, atau kelompok yang salah (mis. "100.50" pada bahasa Indonesia) ditolak, bukan dibuang diam-diam.
    func pastedRaw(_ text: String) -> String? {
        let parts = withoutCurrency(text).components(separatedBy: decimalSeparator)
        guard parts.count <= 2, let integer = groupedDigits(parts[0]) else { return nil }
        guard parts.count == 2 else { return integer }
        guard parts[1].allSatisfy(Self.isDigit) else { return nil }
        return integer + String(Self.rawSeparator) + parts[1]
    }

    func withoutCurrency(_ text: String) -> String {
        let trimmed = text.trimmingCharacters(in: .whitespaces)
        guard !currency.isEmpty, trimmed.hasPrefix(currency) else { return trimmed }
        return String(trimmed.dropFirst(currency.count)).trimmingCharacters(in: .whitespaces)
    }

    /// Digit bulat tanpa pemisah ribuan; nil bila ada karakter lain atau kelompok bukan 1–3 digit lalu tepat 3 digit.
    func groupedDigits(_ text: String) -> String? {
        guard !groupingSeparator.isEmpty, text.contains(groupingSeparator) else {
            return text.allSatisfy(Self.isDigit) ? text : nil
        }
        let groups = text.components(separatedBy: groupingSeparator)
        guard (1...Self.groupSize).contains(groups[0].count),
            groups.dropFirst().allSatisfy({ $0.count == Self.groupSize }),
            groups.allSatisfy({ $0.allSatisfy(Self.isDigit) })
        else { return nil }
        return groups.joined()
    }

    static func isDigit(_ character: Character) -> Bool {
        character.isASCII && character.isNumber
    }

    func value(raw: String) -> Decimal? {
        guard !raw.isEmpty else { return nil }
        let complete = raw.last == Self.rawSeparator ? String(raw.dropLast()) : raw
        return Decimal(string: complete)
    }

    /// Satu pemisah desimal, digit bulat dan pecahan dalam batas.
    func isValid(_ raw: String) -> Bool {
        let parts = raw.split(separator: Self.rawSeparator, omittingEmptySubsequences: false)
        guard parts.count <= 2, (parts.first?.count ?? .zero) <= Self.maximumIntegerDigits else { return false }
        guard parts.count == 2 else { return true }
        return maximumFractionDigits > .zero && parts[1].count <= maximumFractionDigits
    }

    /// Nol di depan dibuang ("007" → "7") dan bagian bulat kosong diisi nol ("." → "0."); kursor ikut bergeser.
    func normalize(_ raw: AmountRawText) -> AmountRawText {
        let integer = raw.text.prefix { $0 != Self.rawSeparator }
        let zeros = integer.prefix { $0 == Self.leadingZero }.count
        let kept = raw.text.dropFirst(zeros)
        let isIntegerBlank = kept.first == nil || kept.first == Self.rawSeparator
        let isZeroAdded = isIntegerBlank && !raw.text.isEmpty
        let text = (isZeroAdded ? String(Self.leadingZero) : String()) + kept
        let caret = raw.caret - min(zeros, raw.caret) + (isZeroAdded ? 1 : 0)
        return AmountRawText(text: text, caret: min(max(caret, .zero), text.count))
    }

    func display(raw: String) -> String {
        guard !raw.isEmpty else { return String() }
        let parts = raw.split(separator: Self.rawSeparator, maxSplits: 1, omittingEmptySubsequences: false)
        let integer = grouped(String(parts.first ?? Substring()))
        let fraction = parts.count > 1 ? decimalSeparator + parts[1] : String()
        guard !currency.isEmpty else { return integer + fraction }
        return currency + Self.prefixSpacing + integer + fraction
    }

    /// Ribuan dikelompokkan tiga digit dengan pemisah locale.
    func grouped(_ digits: String) -> String {
        var groups: [String] = []
        var rest = Substring(digits)
        while rest.count > Self.groupSize {
            groups.insert(String(rest.suffix(Self.groupSize)), at: .zero)
            rest = rest.dropLast(Self.groupSize)
        }
        groups.insert(String(rest), at: .zero)
        return groups.joined(separator: groupingSeparator)
    }
}
