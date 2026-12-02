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
        fixture.service.beforePrepare = { flow.amountDigits = "200000" }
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

    /// Nominal berubah setelah pemeriksaan sukses: pembelian lama tidak lagi berlaku untuk PIN.
    @Test
    func editAfterPreparationNeedsANewCheck() async throws {
        let fixture = await readyFlow()
        let flow = fixture.flow
        try await MutualFundFlowFixture.fillPurchase(on: flow)
        let isReady = await flow.prepare()
        try #require(isReady)
        flow.amountDigits = "200000"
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
        await waitUntil { fixture.service.calls.contains("accounts") }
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
