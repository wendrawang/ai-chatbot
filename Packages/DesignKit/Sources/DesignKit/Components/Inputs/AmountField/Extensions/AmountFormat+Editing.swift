//
//  AmountFormat+Editing.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

import Foundation

extension AmountFormat {
    /// Satu perubahan dari `UITextField` pada teks tampil. Nil = ditolak dan teks tidak berubah (huruf, tanda negatif,
    /// tempelan di luar format bahasa, pemisah desimal kedua, pecahan atau digit bulat melebihi batas). Menghapus
    /// pemisah ribuan atau kode mata uang saja berarti menghapus digit sebelum kursor.
    func edit(_ text: String, range: NSRange, replacement: String) -> AmountEdit? {
        let raw = Array(raw(of: text))
        guard let insert = rawInsert(replacement), !insert.isEmpty || replacement.isEmpty else { return nil }
        let end = rawLength(of: text, before: range.location + range.length)
        var start = rawLength(of: text, before: range.location)
        if replacement.isEmpty, start == end, range.length > .zero {
            start = raw.prefix(start).dropLast().count
        }
        let edited = String(raw[..<start]) + insert + String(raw[end...])
        let normalized = normalize(AmountRawText(text: edited, caret: start + insert.count))
        guard isValid(normalized.text) else { return nil }
        let display = display(raw: normalized.text)
        return AmountEdit(
            text: display,
            value: value(raw: normalized.text),
            caret: displayOffset(of: normalized.caret, in: display)
        )
    }

    /// Jumlah karakter mentah sebelum posisi UTF-16 `offset`.
    func rawLength(of text: String, before offset: Int) -> Int {
        let index = String.Index(utf16Offset: min(max(offset, .zero), text.utf16.count), in: text)
        return raw(of: String(text[..<index])).count
    }

    /// Posisi UTF-16 di teks tampil tepat setelah `caret` karakter mentah; nol = sebelum digit pertama.
    func displayOffset(of caret: Int, in display: String) -> Int {
        var offset = Int.zero
        for character in display {
            let isRaw = rawCharacter(character) != nil
            if caret == .zero, isRaw { return offset }
            offset += character.utf16.count
            if isRaw, rawLength(of: display, before: offset) == caret { return offset }
        }
        return display.utf16.count
    }
}
