//
//  FileCardTests.swift
//  DesignKit
//
//  Created by Wendra on 27/11/26.
//

import SwiftUI
import Testing
import UIKit

@testable import DesignKit

/// Kartu file selebar token dan setinggi yang sama di setiap status dan jenis file, supaya daftar pesan tidak bergeser
/// saat status berganti; nama panjang tetap satu baris.
@MainActor
struct FileCardTests {
    @Test(arguments: [FileCardKind.document, .image])
    func everyStatusKeepsTheSameSize(kind: FileCardKind) throws {
        try FontFace.registerFonts()
        let statuses: [FileCardStatus] = [
            .sending(note: "Mengirim…"),
            .ready(action: "Lihat Detail"),
            .failed(note: "Gagal terkirim", action: "Coba lagi"),
            .failed(note: "Gagal terkirim", action: nil)
        ]
        let sizes = statuses.map { size(of: FileCard(name: "Slip.pdf", kind: kind, status: $0) {}) }
        #expect(sizes[0].width == CustomSizes.FileCard.width.scaledToArtwork)
        #expect(Set(sizes.map(\.height)).count == 1)
        #expect(Set(sizes.map(\.width)).count == 1)
    }

    @Test
    func longNameStaysOnOneLine() throws {
        try FontFace.registerFonts()
        let status = FileCardStatus.ready(action: "Lihat Detail")
        let short = size(of: FileCard(name: "Slip.pdf", kind: .document, status: status) {})
        let longName = String(repeating: "Slip gaji Oktober ", count: 6) + ".pdf"
        let long = size(of: FileCard(name: longName, kind: .document, status: status) {})
        #expect(long == short)
    }
}

// MARK: - Helpers

private extension FileCardTests {
    func size(of content: some View) -> CGSize {
        UIHostingController(rootView: content).sizeThatFits(in: CGSize(width: 375, height: 2_000))
    }
}
