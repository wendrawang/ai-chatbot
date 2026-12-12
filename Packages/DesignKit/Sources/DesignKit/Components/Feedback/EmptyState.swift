//
//  EmptyState.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI

/// Kondisi kosong di tengah wadah: ilustrasi dari pemakai, judul tebal, lalu keterangan abu-abu, semua rata tengah.
/// TODO: Konfirmasi ukuran ilustrasi dan teks dengan Figma; sementara dari foto sketch.
@MainActor
public struct EmptyState<Illustration: View>: View {
    @Environment(\.designColors) private var colors
    private let title: String
    private let message: String
    private let illustration: Illustration

    public init(title: String, message: String, @ViewBuilder illustration: () -> Illustration) {
        self.title = title
        self.message = message
        self.illustration = illustration()
    }

    public var body: some View {
        VStack(spacing: FigmaSize.spacingMedium.scaledToArtwork) {
            illustration
                .frame(width: illustrationSize, height: illustrationSize)
                .accessibilityHidden(true)
            Text(title)
                .designFont(.bodyStrong)
                .foregroundColor(colors.colorsTextPrimaryDark)
            Text(message)
                .designFont(.caption)
                .foregroundColor(colors.colorsTextSecondary)
        }
        .multilineTextAlignment(.center)
        .fixedSize(horizontal: false, vertical: true)
        .frame(maxWidth: .infinity)
        .padding(.vertical, FigmaSize.spacingLarge.scaledToArtwork)
        .accessibilityElement(children: .combine)
    }

    private var illustrationSize: CGFloat { CustomSizes.EmptyState.illustration.scaledToArtwork }
}
