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

/// Ukuran tetap selama memantul: tinggi sudah termasuk jarak pantul, jadi baris table tidak berubah tinggi.
@MainActor
struct TypingDotsTests {
    @Test
    func loaderDotsReserveTheirBounceInARow() {
        let size = measured(.loader)
        let dot = CustomSizes.TypingDots.dot.scaledToArtwork
        let gap = FigmaSize.spacingMedium.scaledToArtwork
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
}

// MARK: - Helpers

private extension TypingDotsTests {
    /// Pembulatan layout ke piksel layar.
    var tolerance: CGFloat { 1 }

    func measured(_ style: TypingDotsStyle) -> CGSize {
        UIHostingController(rootView: TypingDots(style: style).fixedSize())
            .sizeThatFits(in: CGSize(width: 343, height: 2_000))
    }

    func width(dot: CGFloat, gap: CGFloat) -> CGFloat {
        let count = CGFloat(CustomMotion.typingDotDelays.count)
        return count * dot + (count - 1) * gap
    }
}
