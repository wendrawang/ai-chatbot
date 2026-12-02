//
//  AmountFormatTests.swift
//  DesignKitTests
//
//  Created by Wendra on 2/12/26.
//

import Foundation
import Testing

@testable import DesignKit

/// Nominal ditulis ulang setiap ketikan: kode mata uang di depan, pemisah ribuan dan desimal sesuai bahasa, pecahan
/// paling banyak dua digit, dan kursor tetap setelah digit yang baru diketik.
struct AmountFormatTests {
    private let indonesian = AmountFormat(currency: "IDR", locale: Locale(identifier: "id_ID"))
    private let english = AmountFormat(currency: "USD", locale: Locale(identifier: "en_US"))

    @Test
    func typingGroupsThousandsByLanguage() {
        #expect(type("88000000", with: indonesian) == "IDR 88.000.000")
        #expect(type("1500", with: english) == "USD 1,500")
        #expect(indonesian.value(of: "IDR 88.000.000") == 88_000_000)
    }

    /// Titik dan koma yang diketik sama-sama pemisah desimal, karena keyboard desimal mengikuti region perangkat.
    @Test
    func eitherTypedSeparatorStartsTheFraction() {
        #expect(type("1500,5", with: indonesian) == "IDR 1.500,5")
        #expect(type("1500.5", with: indonesian) == "IDR 1.500,5")
        #expect(type("1500,50", with: english) == "USD 1,500.50")
        #expect(english.value(of: "USD 1,500.50") == Decimal(string: "1500.5"))
    }

    @Test
    func fractionLongerThanTwoDigitsOrSecondSeparatorIsRejected() {
        #expect(type("1,505", with: indonesian) == "IDR 1,50")
        #expect(type("1,5,0", with: indonesian) == "IDR 1,50")
        let whole = AmountFormat(currency: "IDR", locale: Locale(identifier: "id_ID"), maximumFractionDigits: .zero)
        #expect(type("15,0", with: whole) == "IDR 150")
    }

    @Test
    func lettersAndLeadingZerosDoNotStay() {
        #expect(type("0075", with: indonesian) == "IDR 75")
        #expect(type("x", with: indonesian).isEmpty)
        #expect(type(",5", with: indonesian) == "IDR 0,5")
    }

    /// Tempelan berformat bahasa yang sama dibaca nilainya, bukan dijadikan digit tambahan.
    @Test
    func pastedFormattedAmountKeepsItsValue() throws {
        let indonesianPaste = try #require(indonesian.edit(String(), range: NSRange(), replacement: "IDR 100.000,00"))
        #expect(indonesianPaste.value == 100_000)
        #expect(indonesianPaste.text == "IDR 100.000,00")
        let englishPaste = try #require(english.edit(String(), range: NSRange(), replacement: "USD 1,500.50"))
        #expect(englishPaste.value == Decimal(string: "1500.5"))
    }

    /// Tempelan yang tidak sesuai format bahasa ditolak utuh, jadi nilai sebelumnya tetap: pemisah ribuan dengan
    /// kelompok bukan tiga digit (mis. "100.50" pada bahasa Indonesia), tanda negatif, atau huruf lain.
    @Test
    func pasteThatDoesNotFitTheLanguageFormatIsRejected() {
        #expect(indonesian.edit(String(), range: NSRange(), replacement: "100.50") == nil)
        #expect(indonesian.edit(String(), range: NSRange(), replacement: "1.50.000") == nil)
        #expect(indonesian.edit(String(), range: NSRange(), replacement: "-500") == nil)
        #expect(indonesian.edit(String(), range: NSRange(), replacement: "500 rupiah") == nil)
        #expect(indonesian.edit(String(), range: NSRange(), replacement: "1.500")?.value == 1_500)
        #expect(english.edit(String(), range: NSRange(), replacement: "100.50")?.value == Decimal(string: "100.5"))
    }

    /// Hapus tepat setelah pemisah ribuan menghapus digit sebelumnya, bukan pemisahnya saja.
    @Test
    func deletingAGroupingSeparatorDeletesTheDigitBeforeIt() throws {
        let text = "IDR 1.500"
        let separator = NSRange(location: 5, length: 1)
        let edit = try #require(indonesian.edit(text, range: separator, replacement: String()))
        #expect(edit.text == "IDR 500")
        #expect(edit.caret == 4)
    }

    /// Digit yang diketik di tengah: kursor tetap tepat setelah digit itu walau pemisah ribuan bergeser.
    @Test
    func caretStaysAfterADigitTypedInTheMiddle() throws {
        let edit = try #require(
            indonesian.edit("IDR 1.500", range: NSRange(location: 4, length: .zero), replacement: "9"))
        #expect(edit.text == "IDR 91.500")
        #expect(edit.caret == 5)
    }

    @Test
    func clearingTheLastDigitEmptiesTheField() throws {
        let edit = try #require(indonesian.edit("IDR 5", range: NSRange(location: 4, length: 1), replacement: String()))
        #expect(edit.text.isEmpty)
        #expect(edit.value == nil)
    }

    @Test
    func valueFromOutsideIsShownInTheLanguageFormat() {
        #expect(indonesian.text(for: Decimal(string: "1500.5")) == "IDR 1.500,5")
        #expect(english.text(for: 1_500) == "USD 1,500")
        #expect(indonesian.text(for: nil).isEmpty)
    }
}

// MARK: - Helpers

private extension AmountFormatTests {
    /// Mengetik satu per satu di posisi kursor, seperti `UITextField`; ketikan yang ditolak tidak mengubah teks.
    func type(_ characters: String, with format: AmountFormat) -> String {
        var text = String()
        var caret = Int.zero
        for character in characters {
            let range = NSRange(location: caret, length: .zero)
            guard let edit = format.edit(text, range: range, replacement: String(character)) else { continue }
            text = edit.text
            caret = edit.caret
        }
        return text
    }
}
