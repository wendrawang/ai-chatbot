//
//  IntentTermsSheet.swift
//  TanyaAI
//
//  Created by Wendra on 4/12/26.
//

import DesignKit
import SwiftUI

/// Isi bottom sheet syarat & ketentuan milik kartu intent: judul, HTML dari host (diminta saat sheet dibuka) lewat
/// `HTMLContent`, lalu "Setuju" yang menempel di bawah sheet. Sheet memakai batas tinggi bawaan (tepat di bawah status
/// bar); isi panjang digulir sheet. Tautan di HTML diteruskan lewat `onOpenLink`. "Setuju" baru aktif setelah HTML
/// digulir sampai bawah (langsung bila isinya muat tanpa digulir).
@MainActor
struct IntentTermsSheet: View {
    @Environment(\.locale) private var locale
    @Environment(\.designColors) private var colors
    /// Ujung HTML pernah terlihat; tetap true walau nasabah menggulir naik lagi.
    @State private var isReadToEnd = false
    /// Isi HTML dari host; nil = belum diminta.
    let terms: IntentLoad<String>?
    let onLoad: () async -> Void
    let onOpenLink: (URL) -> Void
    let onAgree: () -> Void
    let onClose: () -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: FigmaSize.spacingLarge.scaledToArtwork) {
            Text(String(ChatCopy.intentTerms, locale: locale))
                .designFont(.title)
                .foregroundColor(colors.colorsTextPrimaryDark)
                .accessibilityAddTraits(.isHeader)
            content
        }
        .padding(FigmaSize.spacingLarge.scaledToArtwork)
        .bottomSheetFooter { agreeButton }
        .task { await onLoad() }
    }

    @ViewBuilder
    private var content: some View {
        switch terms {
        case .loaded(let html):
            HTMLContent(html: html, style: .original, onOpenLink: onOpenLink) { isReadToEnd = true }
        case .failed:
            IntentLoadFailure(message: .intentTermsFailed) {
                Task { await onLoad() }
            }
        case .loading, nil:
            IntentCardLoading()
        }
    }

    /// Aktif setelah isi dibaca sampai bawah, supaya nasabah tidak menyetujui sesuatu yang belum dibaca.
    private var agreeButton: some View {
        FilledButton(title: String(ChatCopy.intentTermsAgree, locale: locale)) {
            onAgree()
            onClose()
        }
        .disabled(!isReadToEnd)
        .padding(FigmaSize.spacingLarge.scaledToArtwork)
    }
}
