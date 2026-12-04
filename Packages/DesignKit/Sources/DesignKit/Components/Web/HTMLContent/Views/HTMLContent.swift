//
//  HTMLContent.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI

/// Isi HTML dari BE (mis. syarat & ketentuan) setinggi isinya; `style` memilih tampilan apa adanya atau font dan warna
/// DesignKit (bawaan). Digulir oleh wadah
/// pemakai (mis. bottom sheet), bukan oleh web view. Tautan diteruskan ke `onOpenLink`; JavaScript isi tidak jalan.
/// Selama web view masih merender (HTML besar butuh waktu), `LoadingIndicator` tampil supaya area tidak kosong.
/// Hanya untuk dokumen HTML dari BE; pesan chat tetap memakai `MarkdownContent` native, bukan HTML.
@MainActor
public struct HTMLContent: View {
    @Environment(\.designColors) private var colors
    @State private var height: CGFloat = .zero
    private let html: String
    private let style: HTMLContentStyle
    private let onOpenLink: (URL) -> Void

    public init(html: String, style: HTMLContentStyle = .design, onOpenLink: @escaping (URL) -> Void) {
        self.html = html
        self.style = style
        self.onOpenLink = onOpenLink
    }

    public var body: some View {
        ZStack(alignment: .top) {
            HTMLWebView(
                document: document,
                baseURL: baseURL,
                onHeightChange: { height = $0 },
                onOpenLink: onOpenLink
            )
            .frame(height: height)
            loading
        }
        .frame(maxWidth: .infinity)
    }

    /// Web view tetap dipasang (tinggi nol) agar dokumen termuat; spinner hilang begitu tinggi isi terbaca.
    @ViewBuilder
    private var loading: some View {
        if !isRendered {
            LoadingIndicator()
                .padding(.vertical, FigmaSize.spacingMedium.scaledToArtwork)
                .frame(maxWidth: .infinity)
        }
    }

    /// Tinggi isi baru terbaca setelah web view selesai memuat dan merender dokumen.
    private var isRendered: Bool {
        height > .zero
    }

    private var document: String {
        switch style {
        case .original:
            return HTMLTemplate.originalDocument(body: html)
        case .design:
            return HTMLTemplate.document(
                body: html,
                fontSize: DesignFontRole.body.size.scaledToArtwork,
                textColor: colors.colorsTextPrimaryDark,
                linkColor: colors.colorsTextHyperlink
            )
        }
    }

    /// Folder font hanya dibutuhkan `@font-face` gaya DesignKit.
    private var baseURL: URL? {
        switch style {
        case .original:
            return nil
        case .design:
            return HTMLTemplate.fontDirectory
        }
    }
}
