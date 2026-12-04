//
//  IconTextButton.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI

/// Tombol selebar wadah: teks di kiri dan ikon di kanan, mis. "Prospektus" dengan ikon unduh. Tanpa kartu sendiri;
/// pemakai yang memasang `.cardStyle(...)`, jadi satu kartu bisa berisi beberapa tombol (mis. Prospektus | Fund Fact
/// Sheet). Copy, ikon, dan aksi dari pemakai; nonaktif lewat `.disabled(...)` dari pemakai. Isinya mengisi tinggi yang
/// ditawarkan supaya tombol berdampingan sama tinggi; pemakai membatasi barisnya dengan
/// `.fixedSize(horizontal: false, vertical: true)`.
/// TODO: Konfirmasi tinggi, padding, dan warna dengan Figma; sementara dari foto sketch.
@MainActor
public struct IconTextButton: View {
    @Environment(\.designColors) private var colors
    @Environment(\.isEnabled) private var isEnabled
    private let title: String
    private let icon: DesignIcon
    private let onTap: () -> Void

    public init(title: String, icon: DesignIcon, onTap: @escaping () -> Void) {
        self.title = title
        self.icon = icon
        self.onTap = onTap
    }

    public var body: some View {
        Button(action: onTap) {
            HStack(spacing: FigmaSize.spacingMedium.scaledToArtwork) {
                Text(title)
                    .designFont(.body)
                    .foregroundColor(isEnabled ? colors.colorsTextPrimaryDark : colors.colorsTextDisabled)
                    .multilineTextAlignment(.leading)
                    .frame(maxWidth: .infinity, alignment: .leading)
                Image(icon).resizable().scaledToFit()
                    .frame(width: iconSize, height: iconSize)
                    .foregroundColor(isEnabled ? colors.colorsIconDark : colors.colorsIconDisabled)
                    .accessibilityHidden(true)
            }
            .padding(FigmaSize.spacingLarge.scaledToArtwork)
            .frame(maxHeight: .infinity)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }

    private var iconSize: CGFloat { FigmaSize.weightIconSmall.scaledToArtwork }
}
