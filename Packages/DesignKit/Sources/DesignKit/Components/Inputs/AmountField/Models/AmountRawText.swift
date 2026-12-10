//
//  AmountRawText.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

/// Nominal mentah (digit dengan titik desimal, mis. "1500.5") beserta posisi kursor dalam hitungan karakter mentah.
struct AmountRawText: Equatable {
    let text: String
    let caret: Int
}
