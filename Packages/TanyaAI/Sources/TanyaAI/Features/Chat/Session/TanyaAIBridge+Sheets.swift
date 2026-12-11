//
//  TanyaAIBridge+Sheets.swift
//  TanyaAI
//
//  Created by Wendra on 10/12/26.
//

extension TanyaAIBridge {
    /// Sheet dari kartu yang boleh menggantikan `current`: belum ada sheet lain yang tampil, kartu reksa dana asal
    /// masih menunggu transaksi, lalu `ChatSheet.opened` dengan kesiapan dan pesan bridge saat ini. Nil = tidak dibuka.
    func openableSheet(_ candidate: ChatSheet, over current: ChatSheet?, isEnabled: Bool) -> ChatSheet? {
        guard current == nil, isAwaitingTransaction(candidate) else { return nil }
        return candidate.opened(isEnabled: isEnabled, isReady: isReady, messages: messages)
    }
}

// MARK: - Helpers

private extension TanyaAIBridge {
    /// Sheet di luar reksa dana tidak terikat ke kartu yang menunggu transaksi.
    func isAwaitingTransaction(_ candidate: ChatSheet) -> Bool {
        guard let messageID = candidate.mutualFundMessageID else { return true }
        return pendingMutualFund(messageID: messageID) != nil
    }
}
