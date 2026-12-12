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
/// `onReadToEnd` dipanggil begitu isi sudah tergambar dan ujungnya terlihat: di `BottomSheet` setelah digulir sampai
/// bawah (atau langsung bila isi tidak perlu digulir), di luar sheet begitu tergambar. Bisa terpanggil lagi setelah
/// nasabah menggulir naik lalu turun; pemakai cukup menyimpan bahwa ujungnya pernah terlihat.
/// Hanya untuk dokumen HTML dari BE; pesan chat tetap memakai `MarkdownContent` native, bukan HTML.
@MainActor
public struct HTMLContent: View {
    @Environment(\.designColors) private var colors
    @Environment(\.isBottomSheetScrolledToEnd) private var isScrolledToEnd
    @State private var height: CGFloat = .zero
    /// Isi yang sudah tergambar ikut terukur di layout; diisi setelah layout, bersamaan dengan ukuran baru wadah (mis.
    /// `BottomSheet`), supaya `isScrolledToEnd` yang masih milik isi lama (spinner) tidak dianggap sudah dibaca. Dibaca
    /// dari frame web view (nol sebelum tergambar), bukan dari seluruh area: dokumen setinggi spinner tidak mengubah
    /// tinggi area, sehingga perubahannya tidak terlihat di sana.
    @State private var isShown = false
    private let html: String
    private let style: HTMLContentStyle
    private let onOpenLink: (URL) -> Void
    private let onReadToEnd: () -> Void

    public init(
        html: String,
        style: HTMLContentStyle = .design,
        onOpenLink: @escaping (URL) -> Void,
        onReadToEnd: @escaping () -> Void = {}
    ) {
        self.html = html
        self.style = style
        self.onOpenLink = onOpenLink
        self.onReadToEnd = onReadToEnd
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
            .background(
                GeometryReader { proxy in
                    Color.clear.onChange(of: proxy.size.height) { _ in isShown = isRendered }
                }
            )
            loading
        }
        .frame(maxWidth: .infinity)
        .onChange(of: isShown && isScrolledToEnd) { isAtEnd in
            guard isAtEnd else { return }
            onReadToEnd()
        }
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
