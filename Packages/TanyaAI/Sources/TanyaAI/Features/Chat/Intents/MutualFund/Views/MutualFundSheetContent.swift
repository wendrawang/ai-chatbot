//
//  MutualFundSheetContent.swift
//  TanyaAI
//
//  Created by Wendra on 10/12/26.
//

import SwiftUI

/// Isi bottom sheet milik kartu reksa dana: pilihan, syarat & ketentuan, tips, dan PIN. Tips yang disetujui menutup
/// sheet dan kartu terkunci selama validasi host; validasi lolos = `onValidated` (pemakai yang membuka PIN).
@MainActor
struct MutualFundSheetContent: View {
    @ObservedObject var flow: MutualFundFlow
    @Binding var activeSheet: ChatSheet?
    let item: ChatSheet
    let isSubmitting: Bool
    let onSubmit: (String) async throws -> Bool
    let onValidated: () -> Void

    var body: some View {
        switch item {
        case .attachment, .leaveAgent, .referenceLetterChoices, .referenceLetterPIN:
            EmptyView()
        case .mutualFundChoices(_, let field):
            MutualFundChoiceSheet(flow: flow, field: field, onClose: close)
        case .mutualFundTerms:
            MutualFundTermsSheet(flow: flow, onClose: close)
        case .mutualFundTips:
            MutualFundTipsSheet(flow: flow, onConfirm: confirmTips, onCancel: cancelTips)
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

    func confirmTips() {
        activeSheet = nil
        Task {
            guard await flow.confirmTips() else { return }
            onValidated()
        }
    }

    func cancelTips() {
        activeSheet = nil
        flow.cancelTips()
    }
}
