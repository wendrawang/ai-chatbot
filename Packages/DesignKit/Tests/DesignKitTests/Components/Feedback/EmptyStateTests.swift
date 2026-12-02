//
//  EmptyStateTests.swift
//  DesignKitTests
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI
import Testing
import UIKit

@testable import DesignKit

/// Selebar wadah; keterangan panjang turun baris, bukan melebar.
@MainActor
struct EmptyStateTests {
    @Test
    func longMessageWrapsInsideTheWidth() throws {
        try FontFace.registerFonts()
        let short = size(of: state(message: "Kosong."))
        let long = size(of: state(message: String(repeating: "Saat ini tidak ada produk yang tersedia. ", count: 4)))
        #expect(long.width <= 343)
        #expect(long.height > short.height)
    }
}

// MARK: - Helpers

private extension EmptyStateTests {
    func state(message: String) -> some View {
        EmptyState(title: "Produk Tidak Tersedia", message: message) { Color.clear }
    }

    func size(of content: some View) -> CGSize {
        UIHostingController(rootView: content).sizeThatFits(in: CGSize(width: 343, height: 2_000))
    }
}
