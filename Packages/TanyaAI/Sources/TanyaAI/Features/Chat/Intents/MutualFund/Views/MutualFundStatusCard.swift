//
//  MutualFundStatusCard.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI

/// Kartu status reksa dana: `IntentStatusCard` dengan judul, pesan, dan identifier sesuai `kind`. Pembelian berhasil
/// membawa "Lihat Bukti Transaksi" lewat `onOpenReceipt`.
@MainActor
struct MutualFundStatusCard: View {
    @Environment(\.locale) private var locale
    let kind: MutualFundStatusKind
    var onOpenReceipt: (() -> Void)?

    var body: some View {
        IntentStatusCard(title: title, message: message, identifier: identifier, onOpenReceipt: onOpenReceipt)
    }
}

// MARK: - Helpers

private extension MutualFundStatusCard {
    var title: String {
        switch kind {
        case .purchased, .purchasedInHistory:
            return String(ChatCopy.mutualFundPurchasedTitle, locale: locale)
        case .cancelled, .opened:
            return String(ChatCopy.mutualFundTitle, locale: locale)
        }
    }

    var message: String {
        switch kind {
        case .cancelled:
            return String(ChatCopy.mutualFundCancelled, locale: locale)
        case .purchased(let receipt):
            return String(
                format: String(ChatCopy.mutualFundPurchasedMessage, locale: locale),
                locale: locale,
                ChatDateFormat.dayLabel(for: receipt.transactionDate, locale: locale)
            )
        case .purchasedInHistory:
            return String(ChatCopy.mutualFundPurchasedHistory, locale: locale)
        case .opened:
            return String(ChatCopy.mutualFundHistory, locale: locale)
        }
    }

    var identifier: String {
        switch kind {
        case .cancelled:
            return ChatElementIdentifier.mutualFundCancelled
        case .purchased, .purchasedInHistory:
            return ChatElementIdentifier.mutualFundPurchased
        case .opened:
            return ChatElementIdentifier.mutualFundHistory
        }
    }
}
