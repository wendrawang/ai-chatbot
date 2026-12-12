//
//  MutualFundConfirmationSheet.swift
//  TanyaAI
//
//  Created by Wendra on 10/12/26.
//

import DesignKit
import SwiftUI

/// Sheet konfirmasi dari ringkasan pembelian: `ConfirmationPrompt` dengan teks konfirmasi dari host. Konfirmasi =
/// validasi host lalu PIN; Batalkan = kembali ke kartu tanpa validasi.
@MainActor
struct MutualFundConfirmationSheet: View {
    @Environment(\.locale) private var locale
    @ObservedObject var flow: MutualFundFlow
    let onConfirm: () -> Void
    let onCancel: () -> Void

    var body: some View {
        ConfirmationPrompt(
            title: String(ChatCopy.mutualFundConfirmationTitle, locale: locale),
            message: flow.pendingConfirmation ?? String(),
            confirmTitle: String(ChatCopy.intentConfirm, locale: locale),
            cancelTitle: String(ChatCopy.intentCancel, locale: locale),
            onConfirm: onConfirm,
            onCancel: onCancel
        )
    }
}
