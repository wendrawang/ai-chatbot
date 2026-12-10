//
//  ValueRowTests.swift
//  DesignKitTests
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI
import Testing
import UIKit

@testable import DesignKit

/// Baris selebar wadah; judul panjang turun baris sampai dua baris tanpa memotong nilai dan badge di bawahnya.
@MainActor
struct ValueRowTests {
    @Test
    func longTitleGrowsTheRowInsideTheWidth() throws {
        try FontFace.registerFonts()
        let short = size(of: row(title: "Dana Kas"))
        let long = size(of: row(title: String(repeating: "Dana Kas Nusantara Berkelanjutan ", count: 4)))
        #expect(short.width == 343)
        #expect(long.width == 343)
        #expect(long.height > short.height)
    }

    /// Nama produk sepanjang apa pun berhenti di dua baris, jadi tinggi baris tidak terus bertambah.
    @Test
    func titleStopsAtTwoLines() throws {
        try FontFace.registerFonts()
        let long = size(of: row(title: String(repeating: "Dana Kas Nusantara Berkelanjutan ", count: 4)))
        let longer = size(of: row(title: String(repeating: "Dana Kas Nusantara Berkelanjutan ", count: 12)))
        #expect(longer.height == long.height)
    }
}

// MARK: - Helpers

private extension ValueRowTests {
    func row(title: String) -> some View {
        ValueRow(
            title: title,
            value: "IDR 1.835,45",
            onTap: {},
            badge: { ToneBadge(text: "YTM ↗ 7,17%", tone: .positive) }
        )
    }

    func size(of content: some View) -> CGSize {
        UIHostingController(rootView: content).sizeThatFits(in: CGSize(width: 343, height: 2_000))
    }
}
