//
//  TypingDotsTests.swift
//  DesignKit
//
//  Created by Wendra on 19/11/26.
//

import SwiftUI
import Testing
import UIKit

@testable import DesignKit

/// Ukuran tetap selama memantul: tinggi sudah termasuk jarak pantul, jadi baris table tidak berubah tinggi. Titik
/// loader polos berwarna text secondary tanpa gradasi dan garis tepi, dan di titik terbawah pantulan memudar ke
/// `bottomOpacity` (render menangkap nilai akhir animasi setelah `onAppear`).
@MainActor
struct TypingDotsTests {
    @Test
    func loaderDotsReserveTheirBounceInARow() {
        let size = measured(.loader)
        let dot = CustomSizes.TypingDots.dot.scaledToArtwork
        let gap = FigmaSize.spacingSmall.scaledToArtwork
        #expect(abs(size.width - width(dot: dot, gap: gap)) < tolerance)
        #expect(abs(size.height - (dot + CustomSizes.TypingDots.bounce.scaledToArtwork)) < tolerance)
    }

    @Test
    func inlineDotsAreSmallerThanTheLoader() {
        let size = measured(.inline)
        let dot = CustomSizes.TypingDots.inlineDot.scaledToArtwork
        let gap = FigmaSize.spacingSmall.scaledToArtwork
        #expect(abs(size.width - width(dot: dot, gap: gap)) < tolerance)
        #expect(abs(size.height - (dot + CustomSizes.TypingDots.inlineBounce.scaledToArtwork)) < tolerance)
        #expect(size.height < measured(.loader).height)
    }

    @Test
    func loaderDotsAreSolidTextSecondaryAndFadeAtTheBottom() throws {
        let dots = try #require(RenderedImage.png(of: TypingDots(style: .loader).fixedSize(), width: rowWidth))
        let faded = try #require(RenderedImage.png(of: fadedDots.fixedSize(), width: rowWidth))
        #expect(dots == faded, "polos tanpa gradasi dan garis tepi, pudar di bawah")
    }
}

// MARK: - Helpers

private extension TypingDotsTests {
    /// Pembulatan layout ke piksel layar.
    var tolerance: CGFloat { 1 }

    func measured(_ style: TypingDotsStyle) -> CGSize {
        UIHostingController(rootView: TypingDots(style: style).fixedSize())
            .sizeThatFits(in: CGSize(width: 343, height: 2_000))
    }

    var rowWidth: CGFloat {
        width(dot: CustomSizes.TypingDots.dot.scaledToArtwork, gap: FigmaSize.spacingSmall.scaledToArtwork)
    }

    /// Pembanding: tiga lingkaran polos text secondary dengan ukuran dan jarak yang sama, di titik terbawah pantulan
    /// dan sepudar `bottomOpacity`.
    var fadedDots: some View {
        let dot = CustomSizes.TypingDots.dot.scaledToArtwork
        let bounce = CustomSizes.TypingDots.bounce.scaledToArtwork
        return HStack(alignment: .top, spacing: FigmaSize.spacingSmall.scaledToArtwork) {
            ForEach(CustomMotion.typingDotDelays.indices, id: \.self) { _ in
                Circle()
                    .fill(DefaultColorConstants().colorsTextSecondary)
                    .frame(width: dot, height: dot)
                    .opacity(CustomColors.TypingDots.bottomOpacity)
                    .offset(y: bounce)
            }
        }
        .frame(height: dot + bounce, alignment: .top)
    }

    func width(dot: CGFloat, gap: CGFloat) -> CGFloat {
        let count = CGFloat(CustomMotion.typingDotDelays.count)
        return count * dot + (count - 1) * gap
    }
}
