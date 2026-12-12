//
//  FileCard.swift
//  DesignKit
//
//  Created by Wendra on 27/11/26.
//

import SwiftUI

/// Kartu satu file di antara pesan: baris file (kotak ikon merah dan nama file satu baris, dipotong di tengah supaya
/// ekstensi tetap terlihat) di dalam kartu luar, lalu baris bawah dari `FileCardStatus`. Hanya tombol aksi di baris
/// bawah yang bisa diketuk; arti ketukannya milik pemakai (mis. buka detail atau kirim ulang). Baris bawah selalu
/// setinggi tombol, jadi kartu tidak berubah tinggi saat status berganti. Lebar tetap; rata kiri-kanan milik pemakai.
/// TODO: Cocokkan ukuran, warna, dan peran teks dengan Figma; status mengirim dan gagal belum ada desainnya.
@MainActor
public struct FileCard: View {
    @Environment(\.designColors) private var colors
    private let name: String
    private let kind: FileCardKind
    private let status: FileCardStatus
    private let onAction: () -> Void

    public init(name: String, kind: FileCardKind, status: FileCardStatus, onAction: @escaping () -> Void) {
        self.name = name
        self.kind = kind
        self.status = status
        self.onAction = onAction
    }

    public var body: some View {
        VStack(spacing: FigmaSize.spacingMedium.scaledToArtwork) {
            fileRow
            footer
        }
        .padding(FigmaSize.spacingMedium.scaledToArtwork)
        .frame(width: CustomSizes.FileCard.width.scaledToArtwork)
        .cardStyle(isElevated: false, cornerRadius: cornerRadius, outlineColor: outlineColor)
        .accessibilityElement(children: .contain)
    }

    private var fileRow: some View {
        HStack(spacing: FigmaSize.spacingMedium.scaledToArtwork) {
            iconBox
            Text(name)
                .designFont(.body)
                .foregroundColor(colors.colorsTextPrimaryDark)
                .lineLimit(CustomTextLines.fileCard)
                .truncationMode(.middle)
        }
        .padding(FigmaSize.spacingMedium.scaledToArtwork)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle(isElevated: false, cornerRadius: rowCornerRadius)
    }

    /// Abu-abu selama dikirim karena file belum bisa dibuka; merah sesuai Figma setelahnya, juga saat gagal supaya
    /// file tetap dikenali.
    private var iconBox: some View {
        Image(kind.icon).resizable().scaledToFit()
            .foregroundColor(status.isSending ? colors.colorsIconDisabled : colors.colorsIconLight)
            .frame(width: iconSize, height: iconSize)
            .frame(width: boxSize, height: boxSize)
            .background(RoundedRectangle(cornerRadius: iconCornerRadius).fill(iconFill))
            .accessibilityHidden(true)
    }

    private var footer: some View {
        HStack(spacing: FigmaSize.spacingMedium.scaledToArtwork) {
            if status.isSending {
                LoadingIndicator()
            }
            if let note = status.note {
                Text(note)
                    .designFont(.caption)
                    .foregroundColor(status.isFailed ? colors.colorsTextNegative : colors.colorsTextSecondary)
                    .lineLimit(CustomTextLines.fileCard)
            }
            if let action = status.action {
                actionButton(action)
            }
        }
        .frame(maxWidth: .infinity)
        .frame(height: footerHeight)
    }

    private func actionButton(_ title: String) -> some View {
        Button(action: onAction) {
            Text(title)
                .designFont(.body)
                .foregroundColor(colors.colorsTextPrimaryDark)
                .lineLimit(CustomTextLines.fileCard)
                .padding(.horizontal, FigmaSize.spacingLarge.scaledToArtwork)
                .frame(height: footerHeight)
                .overlay(Capsule().strokeBorder(CustomColors.Stroke.strong, lineWidth: outlineWidth))
                .contentShape(Capsule())
        }
        .buttonStyle(.plain)
    }
}

// MARK: - Helpers

private extension FileCard {
    var outlineColor: Color { status.isFailed ? colors.colorsOutlineRed : CustomColors.Stroke.color }
    var iconFill: Color { status.isSending ? colors.colorsSurfaceDisable : colors.colorsIconColored }
    var iconSize: CGFloat { FigmaSize.weightIconSmall.scaledToArtwork }
    var boxSize: CGFloat { CustomSizes.FileCard.iconBox.scaledToArtwork }
    var cornerRadius: CGFloat { CustomSizes.FileCard.cornerRadius.scaledToArtwork }
    var rowCornerRadius: CGFloat { CustomSizes.FileCard.rowCornerRadius.scaledToArtwork }
    var iconCornerRadius: CGFloat { CustomSizes.FileCard.iconCornerRadius.scaledToArtwork }
    var footerHeight: CGFloat { CustomSizes.FileCard.footerHeight.scaledToArtwork }
    var outlineWidth: CGFloat { FigmaSize.weightOutline.scaledToArtwork }
}
