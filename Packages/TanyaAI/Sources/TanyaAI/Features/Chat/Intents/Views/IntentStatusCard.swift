//
//  IntentStatusCard.swift
//  TanyaAI
//
//  Created by Wendra on 4/12/26.
//

import DesignKit
import SwiftUI

/// Kartu status akhir intent (`NoticeCard`): judul dan pesan dari pemakai. Bila `onOpenReceipt` ada, tampil
/// "Lihat Bukti Transaksi" yang membuka deeplink host; tanpa itu kartu hanya teks.
@MainActor
struct IntentStatusCard: View {
    @Environment(\.locale) private var locale
    let title: String
    let message: String
    let identifier: String
    var onOpenReceipt: (() -> Void)?

    var body: some View {
        if let onOpenReceipt {
            NoticeCard(title: title, message: message) {
                icon
            } action: {
                FilledButton(title: String(ChatCopy.intentReceipt, locale: locale), onTap: onOpenReceipt)
                    .accessibilityIdentifier(ChatElementIdentifier.intentReceipt)
            }
            .accessibilityIdentifier(identifier)
        } else {
            NoticeCard(title: title, message: message) { icon }
                .accessibilityIdentifier(identifier)
        }
    }

    private var icon: some View {
        Image(DesignIcon.checkmark).resizable().scaledToFit()
    }
}
