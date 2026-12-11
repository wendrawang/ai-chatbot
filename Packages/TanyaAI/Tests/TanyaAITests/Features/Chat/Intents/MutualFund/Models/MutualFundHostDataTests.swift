//
//  MutualFundHostDataTests.swift
//  TanyaAITests
//
//  Created by Wendra on 9/12/26.
//

import Foundation
import Testing

@testable import TanyaAI

/// Data milik host yang dibawa package antarlangkah: data detail produk yang dibeli, rekening terpilih, dan S&K ke
/// `prepare`, dan hasil `prepare` terakhir yang masih berlaku ke PIN.
@MainActor
struct MutualFundHostDataTests {
    /// Nasabah sempat melihat produk lain: `prepare` tetap menerima data detail produk yang dibeli.
    @Test
    func prepareReceivesTheDetailOfTheBoughtProduct() async throws {
        let fixture = await readyFlow()
        try await view(MutualFundFixture.products[0], on: fixture.flow)
        fixture.flow.backToCatalog()
        try await MutualFundFlowFixture.openPurchase(on: fixture.flow, product: MutualFundFixture.products[1])
        try await prepare(fixture.flow)

        #expect(fixture.service.preparedDetails == ["bravo"])
    }

    /// Detail dari cache (produk yang sama dibuka lagi) tetap membawa data host-nya tanpa meminta ulang.
    @Test
    func cachedDetailKeepsItsHostData() async throws {
        let fixture = await readyFlow()
        try await view(MutualFundFixture.products[0], on: fixture.flow)
        fixture.flow.backToCatalog()
        try await MutualFundFlowFixture.openPurchase(on: fixture.flow, product: MutualFundFixture.products[0])
        try await prepare(fixture.flow)

        #expect(fixture.service.calls.filter { $0 == "detail:alpha" }.count == 1)
        #expect(fixture.service.preparedDetails == ["alpha"])
    }

    /// Rekening yang dipilih (bukan yang pertama di daftar) membawa data host-nya ke `prepare`.
    @Test
    func prepareReceivesTheChosenAccount() async throws {
        let fixture = await readyFlow()
        try await MutualFundFlowFixture.openPurchase(on: fixture.flow)
        await fixture.flow.loadAccounts()
        fixture.flow.selectAccount(MutualFundFixture.accounts[1].id)
        fixture.flow.amount = 100_000
        await MutualFundFlowFixture.agreeTerms(on: fixture.flow)
        let isReady = await fixture.flow.prepare() == .pin
        try #require(isReady)

        #expect(fixture.service.preparedAccounts == ["current"])
    }

    /// S&K dimuat ulang setelah kembali ke informasi produk: `prepare` menerima data host S&K yang disetujui terakhir.
    @Test
    func prepareReceivesTheTermsAgreedInThisPurchase() async throws {
        let fixture = await readyFlow()
        try await MutualFundFlowFixture.openPurchase(on: fixture.flow)
        await MutualFundFlowFixture.agreeTerms(on: fixture.flow)
        fixture.flow.backToReview()
        fixture.flow.confirmProduct()
        try await prepare(fixture.flow)

        #expect(fixture.service.preparedTerms == [2])
    }

    /// S&K gagal dimuat: tidak ada data host untuk ACK, jadi S&K tidak bisa disetujui dan Konfirmasi tetap mati.
    @Test
    func termsWithoutHostDataCannotBeAccepted() async throws {
        let fixture = await readyFlow()
        fixture.service.termsResult = .failure(URLError(.timedOut))
        try await MutualFundFlowFixture.openPurchase(on: fixture.flow)
        await MutualFundFlowFixture.chooseAccount(on: fixture.flow)
        fixture.flow.amount = 100_000
        await MutualFundFlowFixture.agreeTerms(on: fixture.flow)

        #expect(fixture.flow.state.purchase?.isTermsAccepted == false)
        #expect(!fixture.flow.isPurchaseConfirmable)
    }

    /// Pemeriksaan diulang setelah form berubah: PIN membawa hasil pemeriksaan terakhir, bukan yang pertama.
    @Test
    func pinSendsTheLatestPreparation() async throws {
        let fixture = await readyFlow()
        try await MutualFundFlowFixture.preparePurchase(on: fixture.flow)
        fixture.flow.setFeeIncluded(false)
        let isReadyAgain = await fixture.flow.prepare() == .pin
        try #require(isReadyAgain)
        _ = try await fixture.flow.submit(pin: "123456")

        #expect(fixture.service.submittedPreparations == [102], "hasil validasi dari pemeriksaan kedua")
    }

    /// Pembelian selesai: data rekening dan S&K host dilepas. PIN ditolak = data tetap supaya PIN bisa dicoba ulang.
    @Test(arguments: [false, true])
    func hostDataLivesOnlyUntilThePurchaseFinishes(isPINRejected: Bool) async throws {
        let fixture = await readyFlow()
        try await MutualFundFlowFixture.preparePurchase(on: fixture.flow)
        if isPINRejected {
            fixture.service.submitResult = .failure(MutualFundSubmissionError.pinVerification(message: nil))
        }
        _ = try await fixture.flow.submit(pin: "123456")

        #expect(fixture.flow.accountContexts.isEmpty == !isPINRejected)
        #expect((fixture.flow.accountOptions == nil) == !isPINRejected)
        #expect((fixture.flow.termsContext == nil) == !isPINRejected)
    }

    /// Kembali ke informasi produk setelah pemeriksaan: hasil pemeriksaan lama tidak terkirim bersama PIN.
    @Test
    func leavingThePurchaseDropsThePreparation() async throws {
        let fixture = await readyFlow()
        try await MutualFundFlowFixture.preparePurchase(on: fixture.flow)
        fixture.flow.backToReview()
        let receipt = try await fixture.flow.submit(pin: "123456")

        #expect(receipt == nil)
        #expect(fixture.service.submittedPreparations.isEmpty)
    }
}

// MARK: - Helpers

private extension MutualFundHostDataTests {
    func readyFlow() async -> MutualFundFlowFixture {
        let service = MutualFundServiceDouble()
        let flow = MutualFundFlow(service: service)
        await flow.start()
        return MutualFundFlowFixture(flow: flow, service: service)
    }

    func view(_ product: MutualFundProduct, on flow: MutualFundFlow) async throws {
        await waitUntil { flow.state.catalog.products.value != nil }
        flow.choose(product)
        await waitUntil { flow.state.review?.detail.value != nil }
    }

    func prepare(_ flow: MutualFundFlow) async throws {
        await MutualFundFlowFixture.chooseAccount(on: flow)
        flow.amount = 100_000
        await MutualFundFlowFixture.agreeTerms(on: flow)
        let isReady = await flow.prepare() == .pin
        try #require(isReady)
    }
}
