//
//  ToneBadge.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI

/// Label kecil berbentuk kapsul selebar isinya, warnanya dari `tone`. Teks sudah diformat pemakai (mis. "+4,06%").
/// TODO: Ikon panah naik/turun app existing belum ada asetnya; sementara tanda +/− ada di teks dari pemakai.
/// Konfirmasi padding dan warna dengan Figma.
@MainActor
public struct ToneBadge: View {
    @Environment(\.designColors) private var colors
    private let text: String
    private let tone: BadgeTone

    public init(text: String, tone: BadgeTone) {
        self.text = text
        self.tone = tone
    }

    public var body: some View {
        Text(text)
            .designFont(.captionStrong)
            .foregroundColor(textColor)
            .lineLimit(CustomTextLines.chip)
            .padding(.horizontal, FigmaSize.spacingMedium.scaledToArtwork)
            .padding(.vertical, FigmaSize.spacingSmall.scaledToArtwork)
            .background(Capsule().fill(fillColor))
    }
}

// MARK: - Helpers

private extension ToneBadge {
    var textColor: Color {
        switch tone {
        case .positive:
            return colors.colorsTextPositive
        case .negative:
            return colors.colorsTextNegative
        case .neutral:
            return colors.colorsTextPrimaryDark
        }
    }

    var fillColor: Color {
        switch tone {
        case .positive:
            return colors.colorsSurfaceInformative
        case .negative:
            return colors.colorsSurfaceWarning
        case .neutral:
            return colors.colorsSurfaceSelected
        }
    }
}
