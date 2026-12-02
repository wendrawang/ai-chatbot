//
//  StepProgress.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI

/// Kepala alur bertahap di dalam kartu: judul, nama langkah dengan penghitung di kanan (mis. "1/5"), lalu bar progres.
/// Copy dan penghitung sudah diformat pemakai; panjang bar = `current` dari `total` (di luar rentang dipotong).
/// TODO: Konfirmasi ukuran teks, warna, dan tinggi bar dengan Figma; sementara dari foto UX dummy.
@MainActor
public struct StepProgress: View {
    @Environment(\.designColors) private var colors
    private let title: String
    private let step: String
    private let counter: String
    private let current: Int
    private let total: Int

    public init(title: String, step: String, counter: String, current: Int, total: Int) {
        self.title = title
        self.step = step
        self.counter = counter
        self.current = current
        self.total = total
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: FigmaSize.spacingSmall.scaledToArtwork) {
            Text(title)
                .designFont(.cardTitle)
                .foregroundColor(colors.colorsTextPrimaryDark)
                .fixedSize(horizontal: false, vertical: true)
            stepLine
            bar
                .padding(.top, FigmaSize.spacingSmall.scaledToArtwork)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    private var stepLine: some View {
        HStack(alignment: .firstTextBaseline, spacing: FigmaSize.spacingMedium.scaledToArtwork) {
            Text(step)
                .designFont(.caption)
                .foregroundColor(colors.colorsTextSecondary)
                .frame(maxWidth: .infinity, alignment: .leading)
            Text(counter)
                .designFont(.captionStrong)
                .foregroundColor(colors.colorsTextBrand)
        }
        .fixedSize(horizontal: false, vertical: true)
    }

    private var bar: some View {
        Capsule()
            .fill(CustomColors.Stroke.color)
            .frame(height: barHeight)
            .overlay(alignment: .leading) {
                GeometryReader { proxy in
                    Capsule()
                        .fill(colors.colorsOutlineRed)
                        .frame(width: proxy.size.width * fraction)
                }
            }
            .accessibilityHidden(true)
    }
}

// MARK: - Helpers

private extension StepProgress {
    var barHeight: CGFloat { CustomSizes.StepProgress.barHeight.scaledToArtwork }
}

// MARK: - Layout

extension StepProgress {
    /// Bagian bar yang terisi, 0...1; internal supaya batasnya bisa diuji.
    var fraction: CGFloat {
        guard total > .zero else { return .zero }
        return CGFloat(min(max(current, .zero), total)) / CGFloat(total)
    }
}
