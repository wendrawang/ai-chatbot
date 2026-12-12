//
//  ValueRow.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI

/// Satu baris daftar yang bisa diketuk: judul tebal, lalu nilai abu-abu dengan `badge` di sampingnya, chevron di kanan,
/// dan garis pemisah di bawah. Judul maksimal dua baris lalu "…". Teks sudah diformat pemakai. Dibaca VoiceOver
/// sebagai satu tombol.
/// TODO: Konfirmasi ukuran teks dan jarak dengan Figma; sementara dari foto Figma.
@MainActor
public struct ValueRow<Badge: View>: View {
    @Environment(\.designColors) private var colors
    private let title: String
    private let value: String
    private let badge: Badge
    private let onTap: () -> Void

    public init(title: String, value: String, onTap: @escaping () -> Void, @ViewBuilder badge: () -> Badge) {
        self.title = title
        self.value = value
        self.onTap = onTap
        self.badge = badge()
    }

    public var body: some View {
        Button(action: onTap) {
            HStack(spacing: FigmaSize.spacingMedium.scaledToArtwork) {
                content
                Image(DesignIcon.chevronRight).resizable().scaledToFit()
                    .frame(width: iconSize, height: iconSize)
                    .foregroundColor(colors.colorsIconDark)
                    .accessibilityHidden(true)
            }
            .padding(.vertical, FigmaSize.spacingLarge.scaledToArtwork)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .overlay(alignment: .bottom) { SeparatorLine() }
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    private var content: some View {
        VStack(alignment: .leading, spacing: FigmaSize.spacingSmall.scaledToArtwork) {
            Text(title)
                .designFont(.bodyStrong)
                .foregroundColor(colors.colorsTextPrimaryDark)
                .multilineTextAlignment(.leading)
                .lineLimit(CustomTextLines.valueRowTitle)
                .fixedSize(horizontal: false, vertical: true)
            HStack(spacing: FigmaSize.spacingMedium.scaledToArtwork) {
                Text(value)
                    .designFont(.body)
                    .foregroundColor(colors.colorsTextSecondary)
                badge
            }
        }
        .frame(maxWidth: .infinity, alignment: .leading)
    }

    private var iconSize: CGFloat { FigmaSize.weightIconSmall.scaledToArtwork }
}
