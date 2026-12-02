//
//  ChoiceChip.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI

/// Chip pilihan satu baris selebar isinya, mis. periode grafik. Terpilih = latar merah dengan teks putih; belum =
/// bergaris abu-abu. Pilihan dan aksi dari pemakai; nonaktif lewat `.disabled(...)` dari pemakai.
/// TODO: Konfirmasi radius, padding, dan warna dengan Figma; sementara dari foto app existing.
@MainActor
public struct ChoiceChip: View {
    @Environment(\.designColors) private var colors
    @Environment(\.isEnabled) private var isEnabled
    private let title: String
    private let isSelected: Bool
    private let onTap: () -> Void

    public init(title: String, isSelected: Bool, onTap: @escaping () -> Void) {
        self.title = title
        self.isSelected = isSelected
        self.onTap = onTap
    }

    public var body: some View {
        Button(action: onTap) {
            Text(title)
                .designFont(.captionStrong)
                .foregroundColor(textColor)
                .lineLimit(CustomTextLines.chip)
                .padding(.horizontal, FigmaSize.spacingLarge.scaledToArtwork)
                .padding(.vertical, FigmaSize.spacingMedium.scaledToArtwork)
                .cardStyle(
                    isOutlined: !isSelected,
                    isElevated: false,
                    outlineColor: CustomColors.Stroke.strong,
                    fillColor: isSelected ? fillColor : nil
                )
                .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(isSelected ? .isSelected : [])
    }
}

// MARK: - Helpers

private extension ChoiceChip {
    var fillColor: Color {
        isEnabled ? colors.colorsButtonActive : colors.colorsButtonDisable
    }

    var textColor: Color {
        guard isSelected else { return isEnabled ? colors.colorsTextPrimaryDark : colors.colorsTextDisabled }
        return colors.colorsTextPrimaryLight
    }
}
