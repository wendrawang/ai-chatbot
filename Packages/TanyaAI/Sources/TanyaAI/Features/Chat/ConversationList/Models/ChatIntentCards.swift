//
//  ChatIntentCards.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

/// Kartu intent di bawah satu pesan bot. `isEnabled` = halaman tidak dinonaktifkan host; ikut `ChatRowInputs`, jadi
/// baris dibangun ulang saat nilainya berubah.
struct ChatIntentCards {
    var referenceLetter: ReferenceLetterForm?
    var isReferenceLetterEnabled = false
    var mutualFund: MutualFundFlow?
    var isMutualFundEnabled = false
    var isEnabled = true
}
