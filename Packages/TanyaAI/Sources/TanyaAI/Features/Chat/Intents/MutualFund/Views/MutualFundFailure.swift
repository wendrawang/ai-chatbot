//
//  MutualFundFailure.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import DesignKit
import SwiftUI

/// Bagian kartu reksa dana yang gagal dimuat: keterangan singkat lalu "Coba lagi" selebar kartu untuk bagian itu saja.
@MainActor
struct MutualFundFailure: View {
    @Environment(\.locale) private var locale
    let message: ChatCopy
    let onRetry: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: FigmaSize.spacingMedium.scaledToArtwork) {
            StatusCaption(text: String(message, locale: locale))
            FilledButton(
                title: String(ChatCopy.mutualFundRetry, locale: locale),
                variant: .outlined,
                onTap: onRetry
            )
        }
    }
}
