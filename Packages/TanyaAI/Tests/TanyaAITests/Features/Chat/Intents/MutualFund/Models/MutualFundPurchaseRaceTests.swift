//
//  MutualFundPurchaseRaceTests.swift
//  TanyaAITests
//
//  Created by Wendra on 2/12/26.
//

import Foundation
import Testing

@testable import TanyaAI

/// Urutan yang bersaing di langkah pembelian: PIN hanya mengirim pembelian yang sudah diperiksa host, dan jawaban
/// rekening atau S&K yang sudah usang tidak menimpa jawaban terbaru.
@MainActor
@Suite(.serialized)
struct MutualFundPurchaseRaceTests {
    /// Nominal diubah saat host memeriksa: PIN tidak dibuka, dan pembelian yang belum diperiksa tidak terkirim.
    @Test
    func amountChangedDuringPreparationDoesNotOpenThePIN() async throws {
        let fixture = await readyFlow()
        let flow = fixture.flow
        try await MutualFundFlowFixture.fillPurchase(on: flow)
        fixture.service.beforePrepare = { flow.amount = 200_000 }
        let isReady = await flow.prepare()

        #expect(!isReady, "nominal berubah setelah diperiksa; pengguna harus menekan Konfirmasi lagi")
        let receipt = try await flow.submit(pin: "123456")
        #expect(receipt == nil)
        #expect(fixture.service.submittedRequests.isEmpty)
    }

    /// PIN mengirim tepat pembelian yang lolos pemeriksaan host.
    @Test
    func pinSendsTheCheckedPurchase() async throws {
        let fixture = await readyFlow()
        let flow = fixture.flow
        try await MutualFundFlowFixture.fillPurchase(on: flow)
        let isReady = await flow.prepare()
        try #require(isReady)
        _ = try await flow.submit(pin: "123456")

        #expect(fixture.service.submittedRequests == fixture.service.preparedRequests)
    }

    /// Toggle biaya dimatikan setelah pemeriksaan sukses: pembelian lama tidak berlaku, dan pemeriksaan berikutnya
    /// serta PIN mengirim pilihan baru.
    @Test
    func feeToggleIsSentAndNeedsANewCheck() async throws {
        let fixture = await readyFlow()
        let flow = fixture.flow
        try await MutualFundFlowFixture.fillPurchase(on: flow)
        #expect(flow.request?.isFeeIncluded == true, "nyala sejak awal")
        let isReady = await flow.prepare()
        try #require(isReady)
        flow.setFeeIncluded(false)
        #expect(try await flow.submit(pin: "123456") == nil)
        #expect(fixture.service.submittedRequests.isEmpty)

        let isReadyAgain = await flow.prepare()
        try #require(isReadyAgain)
        _ = try await flow.submit(pin: "123456")
        #expect(fixture.service.preparedRequests.map(\.isFeeIncluded) == [true, false])
        #expect(fixture.service.submittedRequests.map(\.isFeeIncluded) == [false])
    }

    /// Nominal berubah setelah pemeriksaan sukses: pembelian lama tidak lagi berlaku untuk PIN.
    @Test
    func editAfterPreparationNeedsANewCheck() async throws {
        let fixture = await readyFlow()
        let flow = fixture.flow
        try await MutualFundFlowFixture.fillPurchase(on: flow)
        let isReady = await flow.prepare()
        try #require(isReady)
        flow.amount = 200_000
        let receipt = try await flow.submit(pin: "123456")

        #expect(receipt == nil)
        #expect(fixture.service.submittedRequests.isEmpty)
    }

    /// Sheet S&K ditutup lalu dibuka lagi saat request pertama berjalan: request kedua sukses lebih dulu, lalu request
    /// pertama berakhir dengan pembatalan. Isi yang sudah tampil tidak berubah menjadi gagal.
    @Test
    func lateTermsFailureDoesNotReplaceLoadedTerms() async throws {
        let fixture = await readyFlow()
        let flow = fixture.flow
        try await MutualFundFlowFixture.openPurchase(on: flow)
        fixture.service.termsReplies = [
            MutualFundReply(delay: 200_000_000, result: .failure(CancellationError())),
            MutualFundReply(delay: .zero, result: .success(MutualFundFixture.terms))
        ]
        let first = Task { await flow.loadTerms() }
        await waitUntil { fixture.service.calls.contains("terms:alpha") }
        await flow.loadTerms()
        #expect(flow.terms == .loaded(MutualFundFixture.terms))
        await first.value

        #expect(flow.terms == .loaded(MutualFundFixture.terms))
    }

    /// Keluar dari langkah pembelian lalu masuk lagi untuk produk yang sama: rekening bawaan dari langkah lama yang
    /// datang lebih dulu tidak dipakai, jawaban langkah baru yang dipakai.
    @Test
    func defaultAccountOfAnEarlierPurchaseStepIsIgnored() async throws {
        let fixture = await readyFlow()
        let flow = fixture.flow
        let saving = MutualFundFixture.accounts.first
        let current = MutualFundFixture.accounts.last
        flow.choose(try #require(MutualFundFixture.products.first))
        await waitUntil { flow.state.review?.detail.value != nil }
        fixture.service.defaultAccountReplies = [
            MutualFundReply(delay: 100_000_000, result: .success(saving)),
            MutualFundReply(delay: 300_000_000, result: .success(current))
        ]
        flow.confirmProduct()
        await waitUntil { fixture.service.calls.contains("defaultAccount:IDR") }
        flow.backToReview()
        flow.confirmProduct()
        await waitUntil { fixture.service.calls.filter { $0 == "defaultAccount:IDR" }.count == 2 }
        try await Task.sleep(nanoseconds: 450_000_000)

        #expect(flow.state.purchase?.account == .loaded(current))
    }

    /// S&K dari langkah pembelian lama tidak mengisi ulang S&K yang dikosongkan saat langkah itu dibuka lagi.
    @Test
    func termsOfAnEarlierPurchaseStepAreIgnored() async throws {
        let fixture = await readyFlow()
        let flow = fixture.flow
        try await MutualFundFlowFixture.openPurchase(on: flow)
        fixture.service.termsReplies = [MutualFundReply(delay: 200_000_000, result: .success("<p>lama</p>"))]
        let first = Task { await flow.loadTerms() }
        await waitUntil { fixture.service.calls.contains("terms:alpha") }
        flow.backToReview()
        flow.confirmProduct()
        await first.value

        #expect(flow.terms == nil, "S&K langkah lama tidak terbawa")
        await flow.loadTerms()
        #expect(fixture.service.calls.filter { $0 == "terms:alpha" }.count == 2)
    }

    @Test
    func lateAccountsFailureDoesNotReplaceLoadedAccounts() async throws {
        let fixture = await readyFlow()
        let flow = fixture.flow
        try await MutualFundFlowFixture.openPurchase(on: flow)
        fixture.service.accountsReplies = [
            MutualFundReply(delay: 200_000_000, result: .failure(CancellationError())),
            MutualFundReply(delay: .zero, result: .success(MutualFundFixture.accounts))
        ]
        let first = Task { await flow.loadAccounts() }
        await waitUntil { fixture.service.calls.contains("accounts:IDR") }
        await flow.loadAccounts()
        await first.value

        #expect(flow.accountOptions == .loaded(MutualFundFixture.accounts))
    }
}

// MARK: - Helpers

private extension MutualFundPurchaseRaceTests {
    func readyFlow() async -> MutualFundFlowFixture {
        let service = MutualFundServiceDouble()
        let flow = MutualFundFlow(service: service)
        await flow.start()
        return MutualFundFlowFixture(flow: flow, service: service)
    }
}
