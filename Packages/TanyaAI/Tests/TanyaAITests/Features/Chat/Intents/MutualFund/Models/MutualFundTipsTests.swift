//
//  MutualFundTipsTests.swift
//  TanyaAITests
//
//  Created by Wendra on 10/12/26.
//

import Foundation
import Testing

@testable import TanyaAI

/// Konfirmasi langkah pembelian: pemeriksaan host, tips yang harus disetujui (bila ada), validasi, lalu PIN.
@MainActor
struct MutualFundTipsTests {
    /// Ada tips: sheet tips dulu, validasi belum berjalan, dan PIN belum boleh dikirim.
    @Test
    func tipsAreConfirmedBeforeValidation() async throws {
        let fixture = try await filledFlow(tips: "Pastikan nominal sesuai.")
        let sheet = await fixture.flow.prepare()

        #expect(sheet == .tips)
        #expect(fixture.flow.pendingTips == "Pastikan nominal sesuai.")
        #expect(!fixture.service.calls.contains("validatePurchase"))
        #expect(try await fixture.flow.submit(pin: "123456") == nil)
        #expect(fixture.service.submittedRequests.isEmpty)
    }

    /// Tips disetujui: validasi menerima hasil pemeriksaan, lalu PIN membawa hasil validasi.
    @Test
    func confirmedTipsValidateThenOpenThePIN() async throws {
        let fixture = try await filledFlow(tips: "Pastikan nominal sesuai.")
        _ = await fixture.flow.prepare()
        let isValidated = await fixture.flow.confirmTips()
        _ = try await fixture.flow.submit(pin: "123456")

        #expect(isValidated)
        #expect(fixture.flow.pendingTips == nil)
        #expect(fixture.service.validatedPreparations == [1])
        #expect(fixture.service.submittedPreparations == [101])
    }

    /// Tanpa tips (nil, teks kosong, atau hanya spasi/baris baru): validasi langsung dalam Konfirmasi yang sama.
    @Test(arguments: [nil, "", "  \n  "] as [String?])
    func purchaseWithoutTipsIsValidatedRightAway(tips: String?) async throws {
        let fixture = try await filledFlow(tips: tips)
        let sheet = await fixture.flow.prepare()

        #expect(sheet == .pin)
        #expect(fixture.service.validatedPreparations == [1])
    }

    /// Validasi gagal: error milik host tampil sekali, PIN tidak dibuka, dan kartu tidak terkunci lagi.
    @Test
    func failedValidationKeepsThePINClosed() async throws {
        let fixture = try await filledFlow(tips: "Pastikan nominal sesuai.")
        fixture.service.validationPurchaseError = URLError(.badServerResponse)
        _ = await fixture.flow.prepare()
        let isValidated = await fixture.flow.confirmTips()

        #expect(!isValidated)
        #expect(fixture.service.presentedErrorCount == 1)
        #expect(fixture.flow.state.purchase?.isPreparing == false)
        #expect(try await fixture.flow.submit(pin: "123456") == nil)
    }

    /// Batal di sheet tips: tidak ada validasi; Konfirmasi berikutnya memeriksa ulang dari awal.
    @Test
    func cancelledTipsNeedANewCheck() async throws {
        let fixture = try await filledFlow(tips: "Pastikan nominal sesuai.")
        _ = await fixture.flow.prepare()
        fixture.flow.cancelTips()
        let isValidated = await fixture.flow.confirmTips()

        #expect(!isValidated)
        #expect(fixture.service.validatedPreparations.isEmpty)
        #expect(await fixture.flow.prepare() == .tips)
        #expect(fixture.service.preparedRequests.count == 2)
    }

    /// Selama validasi, isi kartu tetap terlihat tapi terkunci dan Konfirmasi menjadi loading.
    @Test
    func cardStaysLockedWhileValidating() async throws {
        let fixture = try await filledFlow(tips: "Pastikan nominal sesuai.")
        let flow = fixture.flow
        var isLockedWhileValidating = false
        fixture.service.beforeValidatePurchase = {
            isLockedWhileValidating = flow.state.purchase?.isPreparing == true && !flow.isPurchaseConfirmable
        }
        _ = await flow.prepare()
        _ = await flow.confirmTips()

        #expect(isLockedWhileValidating)
        #expect(flow.state.purchase?.isPreparing == false)
    }

    /// Kartu dibuang bridge selama validasi: hasil yang terlambat tidak membuka PIN atau error host.
    @Test
    func detachedCardIgnoresALateValidation() async throws {
        let fixture = try await filledFlow(tips: "Pastikan nominal sesuai.")
        let flow = fixture.flow
        fixture.service.beforeValidatePurchase = { flow.detach() }
        fixture.service.validationPurchaseError = URLError(.badServerResponse)
        _ = await flow.prepare()

        #expect(await flow.confirmTips() == false)
        #expect(fixture.service.presentedErrorCount == 0)
    }
}

// MARK: - Helpers

private extension MutualFundTipsTests {
    func filledFlow(tips: String?) async throws -> MutualFundFlowFixture {
        let service = MutualFundServiceDouble()
        service.prepareTips = tips
        let flow = MutualFundFlow(service: service)
        await flow.start()
        try await MutualFundFlowFixture.fillPurchase(on: flow)
        return MutualFundFlowFixture(flow: flow, service: service)
    }
}
