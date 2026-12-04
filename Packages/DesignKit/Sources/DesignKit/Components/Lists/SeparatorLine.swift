//
//  SeparatorLine.swift
//  DesignKit
//
//  Created by Wendra on 12/11/26.
//

import SwiftUI

/// Garis pemisah 1 pt: horizontal selebar wadah (bawaan), mis. di antara baris daftar, baris tabel, atau di atas
/// composer; vertikal setinggi wadah, mis. di antara dua tombol dalam satu kartu. Hiasan saja, jadi disembunyikan dari
/// VoiceOver.
@MainActor
public struct SeparatorLine: View {
    @Environment(\.designColors) private var colors
    private let axis: Axis

    public init(axis: Axis = .horizontal) {
        self.axis = axis
    }

    public var body: some View {
        colors.colorsOutlineNetral
            .frame(width: width, height: height)
            .accessibilityHidden(true)
    }

    /// Nil = mengikuti wadah pada sumbu panjang garis.
    private var width: CGFloat? {
        guard axis == .vertical else { return nil }
        return FigmaSize.weightOutline.scaledToArtwork
    }

    private var height: CGFloat? {
        guard axis == .horizontal else { return nil }
        return FigmaSize.weightOutline.scaledToArtwork
    }
}
