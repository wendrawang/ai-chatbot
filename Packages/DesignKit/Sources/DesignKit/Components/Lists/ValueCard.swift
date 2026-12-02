//
//  ValueCard.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI

/// Kartu satu item yang bisa diketuk: gambar bulat dari URL di kiri, judul dengan nilai di kanannya, lalu keterangan
/// dengan `badge` di kanannya. Judul panjang turun baris; nilai dan badge tidak terpotong. Semua teks sudah diformat
/// pemakai. Selama gambar diunduh, atau bila gagal, yang tampil lingkaran abu-abu.
/// TODO: Konfirmasi ukuran gambar, jarak, dan permukaan dengan Figma; sementara dari foto app existing.
@MainActor
public struct ValueCard<Badge: View>: View {
    @Environment(\.designColors) private var colors
    private let imageURL: URL?
    private let title: String
    private let value: String
    private let caption: String
    private let badge: Badge
    private let onTap: () -> Void

    public init(
        imageURL: URL?,
        title: String,
        value: String,
        caption: String,
        onTap: @escaping () -> Void,
        @ViewBuilder badge: () -> Badge
    ) {
        self.imageURL = imageURL
        self.title = title
        self.value = value
        self.caption = caption
        self.onTap = onTap
        self.badge = badge()
    }

    public var body: some View {
        Button(action: onTap) {
            HStack(alignment: .top, spacing: FigmaSize.spacingMedium.scaledToArtwork) {
                image
                VStack(alignment: .leading, spacing: FigmaSize.spacingMedium.scaledToArtwork) {
                    heading
                    footer
                }
            }
            .padding(FigmaSize.spacingLarge.scaledToArtwork)
            .frame(maxWidth: .infinity, alignment: .leading)
            .cardStyle(isElevated: false)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityElement(children: .combine)
        .accessibilityAddTraits(.isButton)
    }

    private var image: some View {
        RemoteImage(url: imageURL, pointSize: imageSize) {
            placeholder
        } fallback: {
            placeholder
        }
        .frame(width: imageSize, height: imageSize)
        .clipShape(Circle())
        .accessibilityHidden(true)
    }

    private var placeholder: some View {
        Circle().fill(colors.colorsSurfaceSelected)
    }

    private var heading: some View {
        HStack(alignment: .top, spacing: FigmaSize.spacingMedium.scaledToArtwork) {
            Text(title)
                .designFont(.bodyStrong)
                .foregroundColor(colors.colorsTextPrimaryDark)
                .multilineTextAlignment(.leading)
                .fixedSize(horizontal: false, vertical: true)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(value)
                .designFont(.bodyStrong)
                .foregroundColor(colors.colorsTextPrimaryDark)
                .fixedSize()
        }
    }

    private var footer: some View {
        HStack(spacing: FigmaSize.spacingMedium.scaledToArtwork) {
            Text(caption)
                .designFont(.caption)
                .foregroundColor(colors.colorsTextSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            badge
                .fixedSize()
        }
    }

    private var imageSize: CGFloat { CustomSizes.ValueCard.image.scaledToArtwork }
}
