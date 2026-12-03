//
//  MutualFundFlowFixture+Purchase.swift
//  TanyaAITests
//
//  Created by Wendra on 2/12/26.
//

import Testing

@testable import TanyaAI

@MainActor
extension MutualFundFlowFixture {
    /// Membawa kartu yang daftar produknya sudah tampil ke langkah pembelian dengan rekening bawaan terisi.
    /// `product` nil = produk pertama.
    static func openPurchase(on flow: MutualFundFlow, product: MutualFundProduct? = nil) async throws {
        await waitUntil { flow.state.catalog.products.value != nil }
        flow.choose(try #require(product ?? MutualFundFixture.products.first))
        await waitUntil { flow.state.review?.detail.value != nil }
        flow.confirmProduct()
        await waitUntil { flow.state.purchase?.account.value != nil }
    }

    /// Langkah pembelian yang siap dikonfirmasi: rekening bawaan, nominal, dan S&K disetujui.
    static func fillPurchase(on flow: MutualFundFlow) async throws {
        try await openPurchase(on: flow)
        flow.amount = 100_000
        flow.acceptTerms()
    }

    /// Seperti di app: PIN hanya dibuka setelah host memeriksa pembelian.
    static func preparePurchase(on flow: MutualFundFlow) async throws {
        try await fillPurchase(on: flow)
        let isReady = await flow.prepare()
        try #require(isReady)
    }
}
