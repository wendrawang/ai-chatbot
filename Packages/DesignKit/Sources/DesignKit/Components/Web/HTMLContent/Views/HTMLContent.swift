//
//  HTMLContent.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI

/// Isi HTML dari BE (mis. syarat & ketentuan) setinggi isinya, dengan font dan warna DesignKit. Digulir oleh wadah
/// pemakai (mis. bottom sheet), bukan oleh web view. Tautan diteruskan ke `onOpenLink`; JavaScript isi tidak jalan.
/// Hanya untuk dokumen HTML dari BE; pesan chat tetap memakai `MarkdownContent` native, bukan HTML.
@MainActor
public struct HTMLContent: View {
    @Environment(\.designColors) private var colors
    @State private var height: CGFloat = .zero
    private let html: String
    private let onOpenLink: (URL) -> Void

    public init(html: String, onOpenLink: @escaping (URL) -> Void) {
        self.html = html
        self.onOpenLink = onOpenLink
    }

    public var body: some View {
        HTMLWebView(
            document: HTMLTemplate.document(
                body: html,
                fontSize: DesignFontRole.body.size.scaledToArtwork,
                textColor: colors.colorsTextPrimaryDark,
                linkColor: colors.colorsTextHyperlink
            ),
            baseURL: HTMLTemplate.fontDirectory,
            onHeightChange: { height = $0 },
            onOpenLink: onOpenLink
        )
        .frame(height: height)
        .frame(maxWidth: .infinity)
    }
}
