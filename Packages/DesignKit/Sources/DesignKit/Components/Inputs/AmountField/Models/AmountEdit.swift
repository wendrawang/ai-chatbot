//
//  AmountEdit.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Hasil satu ketikan atau tempelan: teks tampil baru, nilainya (nil = kosong), dan posisi kursor UTF-16.
struct AmountEdit: Equatable {
    let text: String
    let value: Decimal?
    let caret: Int
}
