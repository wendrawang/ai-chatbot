//
//  ToneBadgeTests.swift
//  DesignKitTests
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI
import Testing

@testable import DesignKit

/// Setiap tone tampil berbeda, jadi naik dan turun tidak tertukar warnanya.
@MainActor
struct ToneBadgeTests {
    @Test
    func tonesLookDifferent() throws {
        try FontFace.registerFonts()
        let positive = RenderedImage.png(of: ToneBadge(text: "+4,06%", tone: .positive), width: 120)
        try #require(positive != nil)
        let negative = RenderedImage.png(of: ToneBadge(text: "+4,06%", tone: .negative), width: 120)
        let neutral = RenderedImage.png(of: ToneBadge(text: "+4,06%", tone: .neutral), width: 120)
        #expect(positive != negative)
        #expect(negative != neutral)
    }
}
