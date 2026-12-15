//
//  SelectionIndicatorTests.swift
//  DesignKitTests
//
//  Created by Wendra on 15/12/26.
//

import SwiftUI
import Testing
import UIKit

@testable import DesignKit

/// Mode `navigation` menampilkan chevron kanan seukuran chevron `ValueRow`, bukan radio, dan tidak berubah saat
/// pilihannya tercatat terpilih.
@MainActor
struct SelectionIndicatorTests {
    private let width: CGFloat = 40

    @Test(arguments: [false, true])
    func navigationShowsTheChevronInsteadOfARadio(isSelected: Bool) throws {
        let navigation = SelectionIndicator(mode: .navigation, isSelected: isSelected)
        let expected = try #require(RenderedImage.png(of: chevron, width: width))
        #expect(size(of: navigation) == size(of: chevron))
        #expect(RenderedImage.png(of: navigation, width: width) == expected)
        let radio = SelectionIndicator(mode: .single, isSelected: isSelected)
        #expect(RenderedImage.png(of: radio, width: width) != expected)
    }
}

// MARK: - Helpers

private extension SelectionIndicatorTests {
    /// Chevron referensi dengan ukuran dan warna yang sama seperti di `ValueRow`.
    var chevron: some View {
        Image(DesignIcon.chevronRight).resizable().scaledToFit()
            .foregroundColor(EnvironmentValues().designColors.colorsIconDark)
            .frame(width: FigmaSize.weightIconSmall.scaledToArtwork, height: FigmaSize.weightIconSmall.scaledToArtwork)
    }

    func size(of content: some View) -> CGSize {
        UIHostingController(rootView: content).sizeThatFits(in: CGSize(width: width, height: width))
    }
}
