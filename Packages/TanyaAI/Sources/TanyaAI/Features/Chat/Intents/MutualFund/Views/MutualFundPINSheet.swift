//
//  MutualFundPINSheet.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI

/// Sheet PIN pembelian reksa dana: `IntentPINSheet` yang membaca pesan PIN salah dari `flow`.
@MainActor
struct MutualFundPINSheet: View {
    @ObservedObject var flow: MutualFundFlow
    @Binding var activeSheet: ChatSheet?
    let item: ChatSheet
    let isSubmitting: Bool
    let onSubmit: (String) async throws -> Bool

    var body: some View {
        IntentPINSheet(
            activeSheet: $activeSheet,
            item: item,
            pinError: flow.state.pinError,
            isSubmitting: isSubmitting,
            onSubmit: onSubmit,
            onTyping: flow.clearPinError,
            onAcknowledgementError: flow.presentError
        )
    }
}
