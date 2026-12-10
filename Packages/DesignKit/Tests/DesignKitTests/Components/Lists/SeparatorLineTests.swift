//
//  SeparatorLineTests.swift
//  DesignKitTests
//
//  Created by Wendra on 4/12/26.
//

import SwiftUI
import Testing
import UIKit

@testable import DesignKit

/// Garis horizontal selebar wadah dan setebal outline; garis vertikal setinggi wadah dan setebal outline.
@MainActor
struct SeparatorLineTests {
    @Test
    func horizontalLineFillsTheWidth() {
        let size = fittingSize(of: SeparatorLine())
        #expect(size.width == 200)
        #expect(size.height == FigmaSize.weightOutline.scaledToArtwork)
    }

    @Test
    func verticalLineFillsTheHeight() {
        let size = fittingSize(of: SeparatorLine(axis: .vertical))
        #expect(size.width == FigmaSize.weightOutline.scaledToArtwork)
        #expect(size.height == 100)
    }

    private func fittingSize(of line: SeparatorLine) -> CGSize {
        UIHostingController(rootView: line).sizeThatFits(in: CGSize(width: 200, height: 100))
    }
}
