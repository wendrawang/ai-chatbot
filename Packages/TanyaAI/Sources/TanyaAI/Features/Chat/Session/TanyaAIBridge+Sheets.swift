//
//  TanyaAIBridge+Sheets.swift
//  TanyaAI
//
//  Created by Wendra on 10/12/26.
//

extension TanyaAIBridge {
    /// Sheet dari kartu yang boleh menggantikan `current` (sheet lama ditutup dulu oleh `bottomSheet`, lalu yang baru
    /// dibuka): sheet lama tidak sedang dikunci, kartu reksa dana asal masih menunggu transaksi, lalu
    /// `ChatSheet.opened` dengan kesiapan dan pesan bridge saat ini. Nil = tidak dibuka, sheet lama tetap.
    func openableSheet(_ candidate: ChatSheet, over current: ChatSheet?, isEnabled: Bool) -> ChatSheet? {
        guard !(current.map(isLocked) ?? false), isAwaitingTransaction(candidate) else { return nil }
        return candidate.opened(isEnabled: isEnabled, isReady: isReady, messages: messages)
    }

    /// Sheet PIN terkunci selama host memeriksa PIN: tidak bisa ditutup dan tidak digantikan sheet lain.
    func isLocked(_ sheet: ChatSheet) -> Bool {
        switch sheet {
        case .referenceLetterPIN(let messageID):
            return isSubmittingReferenceLetter(messageID: messageID)
        case .mutualFundPIN(let messageID):
            return isSubmittingMutualFund(messageID: messageID)
        default:
            return false
        }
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
