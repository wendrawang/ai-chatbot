//
//  ValueCardTests.swift
//  DesignKitTests
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI
import Testing
import UIKit

@testable import DesignKit

/// Kartu selebar wadah; judul panjang turun baris tanpa mendorong nilai keluar.
@MainActor
struct ValueCardTests {
    @Test
    func longTitleGrowsTheCardInsideTheWidth() throws {
        try FontFace.registerFonts()
        let short = size(of: card(title: "Dana Kas"))
        let long = size(of: card(title: String(repeating: "Dana Kas Nusantara Berkelanjutan ", count: 4)))
        #expect(short.width == 343)
        #expect(long.width == 343)
        #expect(long.height > short.height)
    }
}

// MARK: - Helpers

private extension ValueCardTests {
    func card(title: String) -> some View {
        ValueCard(
            imageURL: nil,
            title: title,
            value: "IDR 1.370,52",
            caption: "Rendah",
            onTap: {},
            badge: { ToneBadge(text: "+4,06% /1 tahun", tone: .positive) }
        )
    }

    func size(of content: some View) -> CGSize {
        UIHostingController(rootView: content).sizeThatFits(in: CGSize(width: 343, height: 2_000))
    }
}
