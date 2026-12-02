//
//  KeyValueRow.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI

/// Satu baris informasi: label abu-abu di kiri, nilai rata kanan. Nilai panjang turun baris tanpa mendorong label
/// keluar. Dibaca VoiceOver sebagai satu elemen.
/// TODO: Konfirmasi ukuran teks dan jarak dengan Figma; sementara dari foto app existing.
@MainActor
public struct KeyValueRow: View {
    @Environment(\.designColors) private var colors
    private let label: String
    private let value: String

    public init(label: String, value: String) {
        self.label = label
        self.value = value
    }

    public var body: some View {
        HStack(alignment: .firstTextBaseline, spacing: FigmaSize.spacingMedium.scaledToArtwork) {
            Text(label)
                .designFont(.body)
                .foregroundColor(colors.colorsTextSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(value)
                .designFont(.body)
                .foregroundColor(colors.colorsTextPrimaryDark)
                .multilineTextAlignment(.trailing)
                .frame(maxWidth: .infinity, alignment: .trailing)
        }
        .fixedSize(horizontal: false, vertical: true)
        .accessibilityElement(children: .combine)
    }
}
