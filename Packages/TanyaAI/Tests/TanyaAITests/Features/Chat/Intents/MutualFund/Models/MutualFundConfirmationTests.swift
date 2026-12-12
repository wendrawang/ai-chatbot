//
//  MutualFundConfirmationTests.swift
//  TanyaAITests
//
//  Created by Wendra on 10/12/26.
//

import Foundation
import Testing

@testable import TanyaAI

/// Konfirmasi langkah pembelian: pemeriksaan host, konfirmasi yang harus disetujui (bila ada), validasi, lalu PIN.
@MainActor
struct MutualFundConfirmationTests {
    /// Ada konfirmasi: sheet konfirmasi dulu, validasi belum berjalan, dan PIN belum boleh dikirim.
    @Test
    func confirmationIsAcceptedBeforeValidation() async throws {
        let fixture = try await filledFlow(confirmation: "Pastikan nominal sesuai.")
        let sheet = await fixture.flow.prepare()

        #expect(sheet == .confirmation)
        #expect(fixture.flow.pendingConfirmation == "Pastikan nominal sesuai.")
        #expect(!fixture.service.calls.contains("validatePurchase"))
        #expect(try await fixture.flow.submit(pin: "123456") == nil)
        #expect(fixture.service.submittedRequests.isEmpty)
    }

    /// Konfirmasi disetujui: validasi menerima hasil pemeriksaan, lalu PIN membawa hasil validasi.
    @Test
    func acceptedConfirmationValidatesThenOpensThePIN() async throws {
        let fixture = try await filledFlow(confirmation: "Pastikan nominal sesuai.")
        _ = await fixture.flow.prepare()
        let isValidated = await fixture.flow.acceptConfirmation()
        _ = try await fixture.flow.submit(pin: "123456")

        #expect(isValidated)
        #expect(fixture.flow.pendingConfirmation == nil)
        #expect(fixture.service.validatedPreparations == [1])
        #expect(fixture.service.submittedPreparations == [101])
    }

    /// Tanpa konfirmasi (nil, teks kosong, atau hanya spasi/baris baru): validasi langsung dalam Konfirmasi yang sama.
    @Test(arguments: [nil, "", "  \n  "] as [String?])
    func purchaseWithoutConfirmationIsValidatedRightAway(confirmation: String?) async throws {
        let fixture = try await filledFlow(confirmation: confirmation)
        let sheet = await fixture.flow.prepare()

        #expect(sheet == .pin)
        #expect(fixture.service.validatedPreparations == [1])
    }

    /// Validasi gagal: error milik host tampil sekali, PIN tidak dibuka, dan kartu tidak terkunci lagi.
    @Test
    func failedValidationKeepsThePINClosed() async throws {
        let fixture = try await filledFlow(confirmation: "Pastikan nominal sesuai.")
        fixture.service.validationPurchaseError = URLError(.badServerResponse)
        _ = await fixture.flow.prepare()
        let isValidated = await fixture.flow.acceptConfirmation()

        #expect(!isValidated)
        #expect(fixture.service.presentedErrorCount == 1)
        #expect(fixture.flow.state.purchase?.isPreparing == false)
        #expect(try await fixture.flow.submit(pin: "123456") == nil)
    }

    /// Batal di sheet konfirmasi: tidak ada validasi; Konfirmasi berikutnya memeriksa ulang dari awal.
    @Test
    func cancelledConfirmationNeedsANewCheck() async throws {
        let fixture = try await filledFlow(confirmation: "Pastikan nominal sesuai.")
        _ = await fixture.flow.prepare()
        fixture.flow.cancelConfirmation()
        let isValidated = await fixture.flow.acceptConfirmation()

        #expect(!isValidated)
        #expect(fixture.service.validatedPreparations.isEmpty)
        #expect(await fixture.flow.prepare() == .confirmation)
        #expect(fixture.service.preparedRequests.count == 2)
    }

    /// Selama validasi, isi kartu tetap terlihat tapi terkunci dan Konfirmasi menjadi loading.
    @Test
    func cardStaysLockedWhileValidating() async throws {
        let fixture = try await filledFlow(confirmation: "Pastikan nominal sesuai.")
        let flow = fixture.flow
        var isLockedWhileValidating = false
        fixture.service.beforeValidatePurchase = {
            isLockedWhileValidating = flow.state.purchase?.isPreparing == true && !flow.isPurchaseConfirmable
        }
        _ = await flow.prepare()
        _ = await flow.acceptConfirmation()

        #expect(isLockedWhileValidating)
        #expect(flow.state.purchase?.isPreparing == false)
    }

    /// Kartu dibuang bridge selama validasi: hasil yang terlambat tidak membuka PIN atau error host.
    @Test
    func detachedCardIgnoresALateValidation() async throws {
        let fixture = try await filledFlow(confirmation: "Pastikan nominal sesuai.")
        let flow = fixture.flow
        fixture.service.beforeValidatePurchase = { flow.detach() }
        fixture.service.validationPurchaseError = URLError(.badServerResponse)
        _ = await flow.prepare()

        #expect(await flow.acceptConfirmation() == false)
        #expect(fixture.service.presentedErrorCount == 0)
    }
}

// MARK: - Helpers

private extension MutualFundConfirmationTests {
    func filledFlow(confirmation: String?) async throws -> MutualFundFlowFixture {
        let service = MutualFundServiceDouble()
        service.prepareConfirmation = confirmation
        let flow = MutualFundFlow(service: service)
        await flow.start()
        try await MutualFundFlowFixture.fillPurchase(on: flow)
        return MutualFundFlowFixture(flow: flow, service: service)
    }
}
