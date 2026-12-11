//
//  TypingDots.swift
//  DesignKit
//
//  Created by Wendra on 19/11/26.
//

import SwiftUI

/// Tiga titik yang memantul turun-naik bergiliran dari kiri, tanda jawaban sedang disiapkan atau agen sedang mengetik.
/// Tinggi sudah termasuk jarak pantul, jadi baris table tidak berubah tinggi dan titik tidak terpotong. Animasi hanya
/// hidup selama tampil; Reduce Motion = titik diam di atas. Label aksesibilitas dan posisi milik pemakai.
/// TODO: Konfirmasi ukuran, warna, dan durasi dengan Figma; sementara mengikuti referensi loader.
@MainActor
public struct TypingDots: View {
    @Environment(\.designColors) private var colors
    @Environment(\.accessibilityReduceMotion) private var isReducingMotion
    @State private var isBouncing = false
    private let style: TypingDotsStyle

    public init(style: TypingDotsStyle = .loader) {
        self.style = style
    }

    public var body: some View {
        HStack(alignment: .top, spacing: spacing) {
            ForEach(CustomMotion.typingDotDelays.indices, id: \.self) { index in
                dot(delay: CustomMotion.typingDotDelays[index])
            }
        }
        .frame(height: dotSize + bounceHeight, alignment: .top)
        // Sel table bisa dipakai ulang: animasi dimulai lagi setiap kali tampil dan berhenti saat hilang.
        .onAppear { isBouncing = !isReducingMotion }
        .onDisappear { isBouncing = false }
        .onChange(of: isReducingMotion) { isBouncing = !$0 }
    }

    private func dot(delay: TimeInterval) -> some View {
        Circle()
            .fill(fill)
            .overlay(Circle().strokeBorder(CustomColors.TypingDots.stroke, lineWidth: strokeWidth))
            .frame(width: dotSize, height: dotSize)
            .offset(y: offset)
            .animation(bounce(delay: delay), value: isBouncing)
    }
}

// MARK: - Animation

private extension TypingDots {
    /// Diam = di atas; memantul = turun sejauh jarak pantul lalu bolak-balik ke atas.
    var offset: CGFloat {
        guard isBouncing else { return .zero }
        return bounceHeight
    }

    func bounce(delay: TimeInterval) -> Animation? {
        guard isBouncing else { return nil }
        return .easeInOut(duration: CustomMotion.typingDotBounce).repeatForever(autoreverses: true).delay(delay)
    }
}

// MARK: - Style

private extension TypingDots {
    var dotSize: CGFloat {
        switch style {
        case .loader:
            return CustomSizes.TypingDots.dot.scaledToArtwork
        case .inline:
            return CustomSizes.TypingDots.inlineDot.scaledToArtwork
        }
    }

    var bounceHeight: CGFloat {
        switch style {
        case .loader:
            return CustomSizes.TypingDots.bounce.scaledToArtwork
        case .inline:
            return CustomSizes.TypingDots.inlineBounce.scaledToArtwork
        }
    }

    var spacing: CGFloat {
        switch style {
        case .loader:
            return FigmaSize.spacingMedium.scaledToArtwork
        case .inline:
            return FigmaSize.spacingSmall.scaledToArtwork
        }
    }

    /// Loader: gradasi dari atas (lebih gelap) ke bawah (lebih terang). Inline: satu warna tanpa gradasi.
    var fill: LinearGradient {
        LinearGradient(colors: fillColors, startPoint: .top, endPoint: .bottom)
    }

    /// Inline tanpa garis tepi: lebar garis nol.
    var strokeWidth: CGFloat {
        switch style {
        case .loader:
            return CustomSizes.TypingDots.stroke.scaledToArtwork
        case .inline:
            return .zero
        }
    }

    /// Inline memakai warna yang sama di kedua ujung gradasi, jadi tampil polos.
    var fillColors: [Color] {
        switch style {
        case .loader:
            return [CustomColors.TypingDots.top, CustomColors.TypingDots.bottom]
        case .inline:
            return [colors.colorsIconColored, colors.colorsIconColored]
        }
    }
}
