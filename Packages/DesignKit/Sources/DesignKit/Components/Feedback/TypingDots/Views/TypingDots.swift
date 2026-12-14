//
//  TypingDots.swift
//  DesignKit
//
//  Created by Wendra on 19/11/26.
//

import SwiftUI

/// Tiga titik yang memantul turun-naik bergiliran dari kiri, tanda jawaban sedang disiapkan atau agen sedang mengetik.
/// Titik memudar saat turun dan kembali pekat saat naik. Tinggi sudah termasuk jarak pantul, jadi baris table tidak
/// berubah tinggi dan titik tidak terpotong. Animasi hanya hidup selama tampil; Reduce Motion = titik diam di atas dan
/// pekat. Label aksesibilitas dan posisi milik pemakai.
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
        HStack(alignment: .top, spacing: FigmaSize.spacingSmall.scaledToArtwork) {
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
            .fill(color)
            .frame(width: dotSize, height: dotSize)
            .opacity(opacity)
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

    /// Diam = pekat; memantul = memudar ke `bottomOpacity` di titik terbawah, ikut kurva pantul yang sama.
    var opacity: Double {
        guard isBouncing else { return CustomColors.opaque }
        return CustomColors.TypingDots.bottomOpacity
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

    /// Loader: abu text secondary. Inline: warna ikon tema host. Keduanya polos tanpa gradasi dan garis tepi.
    var color: Color {
        switch style {
        case .loader:
            return colors.colorsTextSecondary
        case .inline:
            return colors.colorsIconColored
        }
    }
}
