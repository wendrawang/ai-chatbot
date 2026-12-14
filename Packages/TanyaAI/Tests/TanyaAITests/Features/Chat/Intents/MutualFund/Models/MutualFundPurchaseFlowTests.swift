//
//  MutualFundPurchaseFlowTests.swift
//  TanyaAITests
//
//  Created by Wendra on 2/12/26.
//

import Foundation
import Testing

@testable import TanyaAI

/// Langkah pembelian: sumber dana kosong saat masuk, daftar rekening dan S&K saat sheet dibuka, pemeriksaan host
/// sebelum PIN, lalu PIN mengakhiri kartu dengan bukti transaksi.
@MainActor
struct MutualFundPurchaseFlowTests {
    /// Reksa dana tidak punya rekening bawaan: sumber dana kosong dan tidak ada request rekening sebelum sheet dibuka.
    @Test
    func confirmingTheProductOpensThePurchaseWithoutAnAccount() async throws {
        let fixture = await readyFlow()
        fixture.flow.amount = 5
        try await MutualFundFlowFixture.openPurchase(on: fixture.flow)

        #expect(fixture.flow.state.step == .purchase)
        #expect(fixture.flow.state.purchase?.account == nil)
        #expect(fixture.flow.amount == nil, "nominal lama tidak terbawa")
        #expect(!fixture.service.calls.contains { $0.hasPrefix("accounts") })
    }

    /// Nasabah memilih sumber dana dari sheet lalu bisa melanjutkan.
    @Test
    func accountChosenFromTheSheetMakesThePurchaseConfirmable() async throws {
        let fixture = await readyFlow()
        let flow = fixture.flow
        try await MutualFundFlowFixture.openPurchase(on: flow)
        flow.amount = 100_000
        await MutualFundFlowFixture.agreeTerms(on: flow)
        #expect(!flow.isPurchaseConfirmable, "sumber dana masih kosong")

        await flow.loadAccounts()
        flow.selectAccount("current")
        #expect(flow.isPurchaseConfirmable)
        #expect(flow.request?.accountID == "current")
    }

    @Test
    func backFromThePurchaseKeepsTheProduct() async throws {
        let fixture = await readyFlow()
        try await MutualFundFlowFixture.openPurchase(on: fixture.flow)
        fixture.flow.backToReview()

        #expect(fixture.flow.state.step == .productDetail)
        #expect(fixture.flow.state.review?.product == MutualFundFixture.products.first)
    }

    @Test
    func accountsLoadOnceAndCanBeSelected() async throws {
        let fixture = await readyFlow()
        try await MutualFundFlowFixture.openPurchase(on: fixture.flow)
        await fixture.flow.loadAccounts()
        await fixture.flow.loadAccounts()
        fixture.flow.selectAccount("current")
        fixture.flow.selectAccount("missing")

        #expect(fixture.service.calls.filter { $0 == "accounts:IDR" }.count == 1)
        #expect(fixture.flow.state.purchase?.account == MutualFundFixture.accounts.last)
    }

    /// Daftar rekening diminta dengan mata uang produk yang dipilih, bukan selalu IDR.
    @Test
    func accountsAreRequestedInTheCurrencyOfTheChosenProduct() async throws {
        let fixture = await readyFlow()
        let product = try #require(MutualFundFixture.products.first { $0.currency == "USD" })
        try await MutualFundFlowFixture.openPurchase(on: fixture.flow, product: product)
        await fixture.flow.loadAccounts()

        #expect(fixture.service.calls.last == "accounts:USD")
    }

    @Test
    func failedTermsCanBeReloaded() async throws {
        let fixture = await readyFlow()
        try await MutualFundFlowFixture.openPurchase(on: fixture.flow)
        fixture.service.termsResult = .failure(URLError(.timedOut))
        await fixture.flow.loadTerms()
        #expect(fixture.flow.terms == .failed)

        fixture.service.termsResult = .success(MutualFundFixture.terms)
        await fixture.flow.loadTerms()
        await fixture.flow.loadTerms()
        #expect(fixture.flow.terms == .loaded(MutualFundFixture.terms))
        #expect(fixture.service.calls.filter { $0 == "terms" }.count == 2)
    }

    @Test
    func confirmNeedsAccountAmountAndTerms() async throws {
        let fixture = await readyFlow()
        let flow = fixture.flow
        try await MutualFundFlowFixture.openPurchase(on: flow)
        flow.amount = 100_000
        #expect(!flow.isPurchaseConfirmable, "sumber dana belum dipilih")
        await MutualFundFlowFixture.chooseAccount(on: flow)
        #expect(!flow.isPurchaseConfirmable, "S&K belum disetujui")
        await MutualFundFlowFixture.agreeTerms(on: flow)
        #expect(flow.isPurchaseConfirmable)
        flow.amount = .zero
        #expect(!flow.isPurchaseConfirmable)

        flow.amount = 100_000
        let request = MutualFundPurchaseRequest(
            productID: "alpha", accountID: "saving", amount: 100_000, currency: "IDR", isFeeIncluded: true)
        #expect(flow.request == request)
    }

    @Test
    func failedPreparationIsShownByTheHost() async throws {
        let fixture = await readyFlow()
        try await MutualFundFlowFixture.fillPurchase(on: fixture.flow)
        fixture.service.prepareError = URLError(.badServerResponse)
        let isReady = await fixture.flow.prepare() == .pin

        #expect(!isReady)
        #expect(fixture.service.presentedErrorCount == 1)
        #expect(fixture.flow.state.purchase?.isPreparing == false)
    }

    @Test
    func successfulPreparationOpensThePIN() async throws {
        let fixture = await readyFlow()
        try await MutualFundFlowFixture.fillPurchase(on: fixture.flow)
        let isReady = await fixture.flow.prepare() == .pin

        #expect(isReady)
        #expect(fixture.service.preparedRequests == [fixture.flow.request].compactMap { $0 })
        #expect(fixture.flow.state.purchase?.isPreparing == false)
    }

    @Test
    func wrongPINShowsTheMessageAndKeepsTheForm() async throws {
        let fixture = await readyFlow()
        try await MutualFundFlowFixture.preparePurchase(on: fixture.flow)
        fixture.service.submitResult = .failure(MutualFundSubmissionError.pinVerification(message: "PIN salah"))
        let receipt = try await fixture.flow.submit(pin: "123456")

        #expect(receipt == nil)
        #expect(fixture.flow.state.pinError == "PIN salah")
        #expect(fixture.flow.state.step == .purchase)
        fixture.flow.clearPinError()
        #expect(fixture.flow.state.pinError == nil)
    }

    @Test
    func incompletePINIsNotSent() async throws {
        let fixture = await readyFlow()
        try await MutualFundFlowFixture.preparePurchase(on: fixture.flow)
        let receipt = try await fixture.flow.submit(pin: "12")

        #expect(receipt == nil)
        #expect(fixture.service.submittedRequests.isEmpty)
    }

    @Test
    func acceptedPINEndsTheCardWithTheReceipt() async throws {
        let fixture = await readyFlow()
        try await MutualFundFlowFixture.preparePurchase(on: fixture.flow)
        let receipt = try await fixture.flow.submit(pin: "123456")

        #expect(receipt == MutualFundFixture.receipt)
        #expect(fixture.flow.state.outcome == .purchased(MutualFundFixture.receipt))
        #expect(fixture.flow.state.purchase == nil)
        let repeated = try await fixture.flow.submit(pin: "123456")
        #expect(repeated == nil)
        #expect(fixture.service.submittedRequests.count == 1)
    }

    @Test
    func failedAcknowledgementIsThrownToThePINSheet() async throws {
        let fixture = await readyFlow()
        try await MutualFundFlowFixture.preparePurchase(on: fixture.flow)
        fixture.service.submitResult = .failure(MutualFundSubmissionError.acknowledgement(message: nil))

        await #expect(throws: MutualFundSubmissionError.self) { try await fixture.flow.submit(pin: "123456") }
        #expect(fixture.flow.state.outcome == nil)
    }

    @Test
    func linksAndReceiptsOpenInTheHost() async throws {
        let fixture = await readyFlow()
        let link = try #require(URL(string: "https://example.com/terms"))
        fixture.flow.openLink(link)
        fixture.flow.openTransactionReceipt(successID: "fund-1")

        #expect(fixture.service.openedLinks == [link])
        #expect(fixture.service.openedReceipts == ["fund-1"])
    }
}

// MARK: - Helpers

private extension MutualFundPurchaseFlowTests {
    func readyFlow() async -> MutualFundFlowFixture {
        let service = MutualFundServiceDouble()
        let flow = MutualFundFlow(service: service)
        await flow.start()
        return MutualFundFlowFixture(flow: flow, service: service)
    }
}
