//
//  MutualFundSheetContent.swift
//  TanyaAI
//
//  Created by Wendra on 10/12/26.
//

import SwiftUI

/// Isi bottom sheet milik kartu reksa dana: pilihan, syarat & ketentuan, tips, dan PIN. Tips yang disetujui menutup
/// sheet, kartu terkunci selama validasi host, lalu sheet PIN dibuka bila lolos.
@MainActor
struct MutualFundSheetContent: View {
    @ObservedObject var flow: MutualFundFlow
    @Binding var activeSheet: ChatSheet?
    let item: ChatSheet
    let isSubmitting: Bool
    let onSubmit: (String) async throws -> Bool

    var body: some View {
        switch item {
        case .attachment, .leaveAgent, .referenceLetterChoices, .referenceLetterPIN:
            EmptyView()
        case .mutualFundChoices(_, let field):
            MutualFundChoiceSheet(flow: flow, field: field, onClose: close)
        case .mutualFundTerms:
            MutualFundTermsSheet(flow: flow, onClose: close)
        case .mutualFundTips(let messageID):
            MutualFundTipsSheet(flow: flow, onConfirm: { confirmTips(messageID: messageID) }, onCancel: cancelTips)
        case .mutualFundPIN:
            MutualFundPINSheet(
                flow: flow,
                activeSheet: $activeSheet,
                item: item,
                isSubmitting: isSubmitting,
                onSubmit: onSubmit
            )
        }
    }
}

// MARK: - Actions

private extension MutualFundSheetContent {
    func close() {
        activeSheet = nil
    }

    /// PIN hanya dibuka bila validasi lolos dan belum ada sheet lain yang tampil.
    func confirmTips(messageID: String) {
        activeSheet = nil
        Task {
            guard await flow.confirmTips(), activeSheet == nil else { return }
            activeSheet = .mutualFundPIN(messageID: messageID)
        }
    }

    func cancelTips() {
        activeSheet = nil
        flow.cancelTips()
    }
}
