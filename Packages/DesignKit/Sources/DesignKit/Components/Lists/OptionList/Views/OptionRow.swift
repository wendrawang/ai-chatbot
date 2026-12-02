//
//  OptionRow.swift
//  DesignKit
//
//  Created by Wendra on 12/11/26.
//

import SwiftUI

/// Satu baris pilihan: teks pilihan, penanda di kanan (radio untuk `.single`, kotak centang untuk `.multiple`), dan
/// garis pemisah di bawahnya. Dipakai `OptionList` di bottom sheet, dan langsung oleh pemakai untuk pilihan yang tampil
/// di dalam kartu. Status terpilih dan aksi milik pemakai.
@MainActor
public struct OptionRow: View {
    @Environment(\.designColors) private var colors
    private let item: OptionItem
    private let mode: OptionSelectionMode
    private let isSelected: Bool
    private let onTap: () -> Void

    public init(item: OptionItem, mode: OptionSelectionMode, isSelected: Bool, onTap: @escaping () -> Void) {
        self.item = item
        self.mode = mode
        self.isSelected = isSelected
        self.onTap = onTap
    }

    public var body: some View {
        Button(action: onTap) {
            HStack(spacing: FigmaSize.spacingMedium.scaledToArtwork) {
                label
                SelectionIndicator(mode: mode, isSelected: isSelected)
            }
            .padding(.vertical, FigmaSize.spacingLarge.scaledToArtwork)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .overlay(alignment: .bottom) { SeparatorLine() }
        .accessibilityLabel(item.title)
        .accessibilityValue(item.subtitle ?? String())
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }

    // TODO: Typography, warna dan jarak subtitle sementara; menunggu spesifikasi Figma.
    private var label: some View {
        VStack(alignment: .leading, spacing: FigmaSize.spacingSmall.scaledToArtwork) {
            Text(item.title)
                .designFont(.body)
                .foregroundColor(colors.colorsTextPrimaryDark)
            if let subtitle = item.subtitle {
                Text(subtitle)
                    .designFont(.caption)
                    .foregroundColor(colors.colorsTextSecondary)
            }
        }
        .multilineTextAlignment(.leading)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity, alignment: .leading)
    }
}
