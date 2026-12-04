//
//  IntentStepActions.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import DesignKit
import SwiftUI

/// "Batalkan" dan "Konfirmasi" berdampingan dengan lebar sama di bawah langkah kartu intent. Selama `isLoading`,
/// Konfirmasi diganti spinner dan Batalkan nonaktif.
@MainActor
struct IntentStepActions: View {
    @Environment(\.locale) private var locale
    let isConfirmEnabled: Bool
    var isLoading = false
    let onCancel: () -> Void
    let onConfirm: () -> Void

    var body: some View {
        HStack(spacing: FigmaSize.spacingMedium.scaledToArtwork) {
            FilledButton(title: String(ChatCopy.intentCancel, locale: locale), variant: .outlined, onTap: onCancel)
                .disabled(isLoading)
                .accessibilityIdentifier(ChatElementIdentifier.intentCancel)
            confirm
        }
    }

    @ViewBuilder
    private var confirm: some View {
        if isLoading {
            IntentCardLoading()
        } else {
            FilledButton(title: String(ChatCopy.intentConfirm, locale: locale), onTap: onConfirm)
                .disabled(!isConfirmEnabled)
                .accessibilityIdentifier(ChatElementIdentifier.intentConfirm)
        }
    }
}
