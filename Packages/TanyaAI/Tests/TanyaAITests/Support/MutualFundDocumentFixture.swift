//
//  MutualFundDocumentFixture.swift
//  TanyaAITests
//
//  Created by Wendra on 15/12/26.
//

import Foundation

@testable import TanyaAI

/// Kartu reksa dana dengan folder salinan dokumen miliknya sendiri.
@MainActor
struct MutualFundDocumentFixture {
    let flow: MutualFundFlow
    let service: MutualFundServiceDouble
    let folder: URL
}

@MainActor
extension MutualFundDocumentFixture {
    /// Kartu yang sudah di langkah informasi produk `product` (nil = produk pertama). `isPageOpen` false = halaman
    /// sudah ditutup, seperti bridge yang sudah dilepas.
    static func review(
        product: MutualFundProduct? = nil,
        isPageOpen: @escaping () -> Bool = { true }
    ) async throws -> MutualFundDocumentFixture {
        let service = MutualFundServiceDouble()
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        let flow = MutualFundFlow(service: service, onDocumentFolder: { isPageOpen() ? folder : nil })
        await flow.start()
        try await MutualFundFlowFixture.openReview(on: flow, product: product)
        return MutualFundDocumentFixture(flow: flow, service: service, folder: folder)
    }
}
