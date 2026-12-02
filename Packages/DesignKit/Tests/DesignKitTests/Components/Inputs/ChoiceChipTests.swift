//
//  ChoiceChipTests.swift
//  DesignKitTests
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI
import Testing
import UIKit

@testable import DesignKit

/// Selebar isinya; terpilih dan nonaktif tampil berbeda tanpa mengubah ukuran.
@MainActor
struct ChoiceChipTests {
    @Test
    func chipHugsItsTitle() throws {
        try FontFace.registerFonts()
        let short = size(of: ChoiceChip(title: "1 Hari", isSelected: false) {})
        let long = size(of: ChoiceChip(title: "3 Bulan terakhir", isSelected: true) {})
        #expect(short.width < long.width)
        #expect(short.height == long.height)
    }

    @Test
    func selectionAndDisablingChangeTheLook() throws {
        try FontFace.registerFonts()
        let selected = RenderedImage.png(of: ChoiceChip(title: "1 Tahun", isSelected: true) {}, width: 120)
        try #require(selected != nil)
        let unselected = RenderedImage.png(of: ChoiceChip(title: "1 Tahun", isSelected: false) {}, width: 120)
        let disabled = RenderedImage.png(
            of: ChoiceChip(title: "1 Tahun", isSelected: true) {}.disabled(true),
            width: 120
        )
        #expect(selected != unselected)
        #expect(selected != disabled)
    }
}

// MARK: - Helpers

private extension ChoiceChipTests {
    func size(of content: some View) -> CGSize {
        UIHostingController(rootView: content).sizeThatFits(in: CGSize(width: 343, height: 200))
    }
}
