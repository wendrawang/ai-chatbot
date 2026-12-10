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
    /// Membuka bukti transaksi reksa dana di host untuk `success-id` ini; dipakai kartu dari history yang tidak punya
    /// flow.
    var openMutualFundReceipt: (String) -> Void = { _ in }
    var isEnabled = true
}
