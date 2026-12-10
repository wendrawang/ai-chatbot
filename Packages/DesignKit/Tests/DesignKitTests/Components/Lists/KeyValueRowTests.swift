//
//  KeyValueRowTests.swift
//  DesignKitTests
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI
import Testing
import UIKit

@testable import DesignKit

/// Nilai panjang turun baris di dalam wadah, bukan terpotong atau melebar.
@MainActor
struct KeyValueRowTests {
    @Test
    func longValueWrapsInsideTheWidth() throws {
        try FontFace.registerFonts()
        let short = size(of: KeyValueRow(label: "Tipe pembelian", value: "Sekaligus"))
        let long = size(
            of: KeyValueRow(label: "Tipe pembelian", value: String(repeating: "Sekaligus / Berjangka ", count: 4))
        )
        #expect(long.width <= 343)
        #expect(long.height > short.height)
    }
}

// MARK: - Helpers

private extension KeyValueRowTests {
    func size(of content: some View) -> CGSize {
        UIHostingController(rootView: content).sizeThatFits(in: CGSize(width: 343, height: 2_000))
    }
}
