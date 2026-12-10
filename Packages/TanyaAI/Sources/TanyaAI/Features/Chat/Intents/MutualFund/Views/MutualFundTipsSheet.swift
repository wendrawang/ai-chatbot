//
//  MutualFundTipsSheet.swift
//  TanyaAI
//
//  Created by Wendra on 10/12/26.
//

import DesignKit
import SwiftUI

/// Sheet konfirmasi tips dari ringkasan pembelian: `ConfirmationPrompt` dengan teks tips dari host. Konfirmasi =
/// validasi host lalu PIN; Batalkan = kembali ke kartu tanpa validasi.
@MainActor
struct MutualFundTipsSheet: View {
    @Environment(\.locale) private var locale
    @ObservedObject var flow: MutualFundFlow
    let onConfirm: () -> Void
    let onCancel: () -> Void

    var body: some View {
        ConfirmationPrompt(
            title: String(ChatCopy.mutualFundTipsTitle, locale: locale),
            message: flow.pendingTips ?? String(),
            confirmTitle: String(ChatCopy.intentConfirm, locale: locale),
            cancelTitle: String(ChatCopy.intentCancel, locale: locale),
            onConfirm: onConfirm,
            onCancel: onCancel
        )
    }
}
