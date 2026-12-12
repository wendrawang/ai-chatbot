//
//  StepCard.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI

/// Kartu alur bertahap di antara pesan: judul, subjudul, garis pemisah, `StepIndicator`, lalu isi langkah dari pemakai.
/// Tinggi kartu mengikuti isi, jadi berganti langkah membuat kartu memanjang atau memendek. Permukaan dan padding dalam
/// milik kartu ini; isi tidak perlu menambah padding sendiri.
/// TODO: Konfirmasi ukuran teks, jarak, dan permukaan kartu dengan Figma; sementara dari foto Figma yang terpotong.
@MainActor
public struct StepCard<Content: View>: View {
    @Environment(\.designColors) private var colors
    private let title: String
    private let subtitle: String
    private let current: Int
    private let total: Int
    private let stepDescription: String
    private let content: Content

    /// `stepDescription` dibacakan VoiceOver untuk penanda langkah, mis. "Langkah 1 dari 5 · Pilih produk".
    public init(
        title: String,
        subtitle: String,
        current: Int,
        total: Int,
        stepDescription: String,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.subtitle = subtitle
        self.current = current
        self.total = total
        self.stepDescription = stepDescription
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: FigmaSize.spacingLarge.scaledToArtwork) {
            heading
            SeparatorLine()
            StepIndicator(current: current, total: total, accessibilityText: stepDescription)
            content
        }
        .padding(FigmaSize.spacingLarge.scaledToArtwork)
        .frame(maxWidth: .infinity, alignment: .leading)
        // Sama dengan `NoticeCard`: kartu dengan bayangan, tanpa garis tepi.
        .cardStyle(isOutlined: false)
        .accessibilityElement(children: .contain)
    }

    private var heading: some View {
        VStack(alignment: .leading, spacing: FigmaSize.spacingSmall.scaledToArtwork) {
            Text(title)
                .designFont(.cardTitle)
                .foregroundColor(colors.colorsTextPrimaryDark)
                .accessibilityAddTraits(.isHeader)
            Text(subtitle)
                .designFont(.body)
                .foregroundColor(colors.colorsTextSecondary)
        }
        .fixedSize(horizontal: false, vertical: true)
    }
}
