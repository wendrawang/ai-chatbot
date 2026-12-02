//
//  ProportionBar.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI

/// Kotak bergaris berisi judul, bar bertumpuk selebar wadah (lebar tiap bagian sebanding bobotnya), lalu legenda: kotak
/// warna, label, dan nilai rata kanan. Bagian berbobot nol hanya tampil di legenda. Teks dan warna dari pemakai.
/// TODO: Konfirmasi ukuran, jarak, dan radius dengan Figma; sementara dari foto sketch.
@MainActor
public struct ProportionBar: View {
    @Environment(\.designColors) private var colors
    private let title: String
    private let segments: [ProportionSegment]

    public init(title: String, segments: [ProportionSegment]) {
        self.title = title
        self.segments = segments
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: FigmaSize.spacingLarge.scaledToArtwork) {
            Text(title)
                .designFont(.bodyStrong)
                .foregroundColor(colors.colorsTextPrimaryDark)
            bar
            VStack(alignment: .leading, spacing: FigmaSize.spacingMedium.scaledToArtwork) {
                ForEach(segments) { legendRow($0) }
            }
        }
        .padding(FigmaSize.spacingLarge.scaledToArtwork)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle(isElevated: false)
    }

    private var bar: some View {
        GeometryReader { proxy in
            HStack(spacing: .zero) {
                ForEach(segments) { segment in
                    segment.color.frame(width: proxy.size.width * fraction(of: segment))
                }
            }
        }
        .frame(height: CustomSizes.ProportionBar.height.scaledToArtwork)
        .background(CustomColors.Stroke.color)
        .accessibilityHidden(true)
    }

    private func legendRow(_ segment: ProportionSegment) -> some View {
        HStack(spacing: FigmaSize.spacingMedium.scaledToArtwork) {
            segment.color
                .frame(width: swatchSize, height: swatchSize)
                .accessibilityHidden(true)
            Text(segment.label)
                .designFont(.body)
                .foregroundColor(colors.colorsTextSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(segment.valueText)
                .designFont(.bodyStrong)
                .foregroundColor(colors.colorsTextPrimaryDark)
        }
        .accessibilityElement(children: .combine)
    }
}

// MARK: - Helpers

extension ProportionBar {
    /// Bagian bar untuk satu segmen, 0...1; bobot negatif dianggap nol.
    func fraction(of segment: ProportionSegment) -> CGFloat {
        let total = segments.map { max($0.weight, .zero) }.reduce(.zero, +)
        guard total > .zero else { return .zero }
        return CGFloat(max(segment.weight, .zero) / total)
    }
}

private extension ProportionBar {
    var swatchSize: CGFloat { CustomSizes.ProportionBar.swatch.scaledToArtwork }
}
