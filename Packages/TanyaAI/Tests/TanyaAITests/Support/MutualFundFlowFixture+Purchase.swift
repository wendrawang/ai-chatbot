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
    /// Membawa kartu yang daftar produknya sudah tampil ke langkah informasi produk dengan detail yang sudah dimuat.
    /// `product` nil = produk pertama.
    static func openReview(on flow: MutualFundFlow, product: MutualFundProduct? = nil) async throws {
        await waitUntil { flow.state.catalog.products.value != nil }
        flow.choose(try #require(product ?? MutualFundFixture.products.first))
        await waitUntil { flow.state.review?.detail.value != nil }
    }

    /// Membawa kartu yang daftar produknya sudah tampil ke langkah pembelian (sumber dana masih kosong).
    /// `product` nil = produk pertama.
    static func openPurchase(on flow: MutualFundFlow, product: MutualFundProduct? = nil) async throws {
        try await openReview(on: flow, product: product)
        flow.confirmProduct()
        try #require(flow.state.purchase != nil)
    }

    /// Seperti nasabah: buka sheet sumber dana lalu pilih rekening pertama.
    static func chooseAccount(on flow: MutualFundFlow) async {
        await flow.loadAccounts()
        flow.selectAccount(MutualFundFixture.accounts[0].id)
    }

    /// Langkah pembelian yang siap dikonfirmasi: rekening dipilih, nominal diisi, dan S&K dimuat lalu disetujui.
    static func fillPurchase(on flow: MutualFundFlow) async throws {
        try await openPurchase(on: flow)
        await chooseAccount(on: flow)
        flow.amount = 100_000
        await agreeTerms(on: flow)
    }

    /// Seperti nasabah: buka sheet S&K (isi dimuat) lalu setuju.
    static func agreeTerms(on flow: MutualFundFlow) async {
        await flow.loadTerms()
        flow.acceptTerms()
    }

    /// Seperti di app: PIN hanya dibuka setelah host memeriksa dan memvalidasi pembelian (tanpa konfirmasi).
    static func preparePurchase(on flow: MutualFundFlow) async throws {
        try await fillPurchase(on: flow)
        let sheet = await flow.prepare()
        try #require(sheet == .pin)
    }
}
