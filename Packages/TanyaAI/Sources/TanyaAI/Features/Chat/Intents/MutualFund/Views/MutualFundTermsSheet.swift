//
//  MutualFundTermsSheet.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import DesignKit
import SwiftUI

/// Isi bottom sheet syarat & ketentuan: judul, HTML dari host (diambil saat sheet dibuka) lewat `HTMLContent`, lalu
/// "Setuju" yang menempel di bawah sheet. Sheet memakai batas tinggi bawaan (tepat di bawah status bar); isi panjang
/// digulir sheet. Tautan di HTML diteruskan ke host lewat `MutualFundService.openLink(_:)`.
@MainActor
struct MutualFundTermsSheet: View {
    @Environment(\.locale) private var locale
    @Environment(\.designColors) private var colors
    @ObservedObject var flow: MutualFundFlow
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: FigmaSize.spacingLarge.scaledToArtwork) {
            Text(String(ChatCopy.mutualFundTerms, locale: locale))
                .designFont(.title)
                .foregroundColor(colors.colorsTextPrimaryDark)
                .accessibilityAddTraits(.isHeader)
            content
        }
        .padding(FigmaSize.spacingLarge.scaledToArtwork)
        .bottomSheetFooter { agreeButton }
        .task { await flow.loadTerms() }
    }

    @ViewBuilder
    private var content: some View {
        switch flow.terms {
        case .loaded(let html):
            HTMLContent(html: html, style: .original, onOpenLink: flow.openLink)
        case .failed:
            MutualFundFailure(message: .mutualFundTermsFailed) {
                Task { await flow.loadTerms() }
            }
        case .loading, nil:
            IntentCardLoading()
        }
    }

    /// Aktif setelah isi tampil, supaya nasabah tidak menyetujui sesuatu yang belum dibaca.
    private var agreeButton: some View {
        FilledButton(title: String(ChatCopy.mutualFundTermsAgree, locale: locale)) {
            flow.acceptTerms()
            onClose()
        }
        .disabled(flow.terms?.value == nil)
        .padding(FigmaSize.spacingLarge.scaledToArtwork)
    }
}
