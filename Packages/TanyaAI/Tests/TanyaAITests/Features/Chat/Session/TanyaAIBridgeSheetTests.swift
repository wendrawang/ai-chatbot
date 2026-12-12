//
//  TanyaAIBridgeSheetTests.swift
//  TanyaAITests
//
//  Created by Wendra on 11/12/26.
//

import Foundation
import Testing

@testable import TanyaAI

/// Gerbang sheet dari kartu dengan nilai saat hasil Konfirmasi tiba: sheet lain ditutup dulu lalu hasilnya dibuka,
/// kecuali PIN yang sedang diperiksa host, halaman nonaktif, atau kartu yang tidak lagi menunggu transaksi.
@MainActor
@Suite(.serialized)
struct TanyaAIBridgeSheetTests {
    /// Konfirmasi kartu A ditahan, pilihan kartu B dibuka, lalu jawaban A tiba: sheet B ditutup dan sheet konfirmasi
    /// (atau PIN tanpa konfirmasi) milik A dibuka.
    @Test(arguments: [nil, "Konfirmasi"])
    func lateConfirmationReplacesAnotherCardSheet(confirmation: String?) async throws {
        let fixture = twoCards(confirmation: confirmation)
        let release = try await holdConfirmation(of: fixture)
        let choicesB = ChatSheet.mutualFundChoices(messageID: "b", field: .account)
        let shown = try #require(fixture.bridge.openableSheet(choicesB, over: nil, isEnabled: true))

        let sheetA = try #require(await release())
        #expect(fixture.bridge.openableSheet(sheetA, over: shown, isEnabled: true) == sheetA)
    }

    /// PIN kartu B sedang diperiksa host saat jawaban A tiba: PIN B tetap, hasil A diabaikan.
    @Test
    func lateConfirmationKeepsALockedPIN() async throws {
        let fixture = twoCards(confirmation: nil)
        let bridge = fixture.bridge
        try await MutualFundFlowFixture.preparePurchase(on: try #require(bridge.mutualFunds["b"]))
        let release = try await holdConfirmation(of: fixture)
        var submits: [CheckedContinuation<Void, Never>] = []
        fixture.service.beforeSubmit = { await withCheckedContinuation { submits.append($0) } }
        let submitB = Task { try await bridge.submitMutualFund(pin: "123456", messageID: "b") }
        await waitUntil { submits.count == 1 }
        let pinB = ChatSheet.mutualFundPIN(messageID: "b")
        #expect(bridge.isLocked(pinB))

        let sheetA = try #require(await release())
        #expect(bridge.openableSheet(sheetA, over: pinB, isEnabled: true) == nil)
        submits.forEach { $0.resume() }
        _ = try await submitB.value
    }

    /// Host menonaktifkan halaman selama Konfirmasi berjalan: jawaban yang tiba belakangan tidak membuka sheet.
    @Test
    func lateConfirmationIsIgnoredOnADisabledPage() async throws {
        let fixture = twoCards(confirmation: "Konfirmasi")
        let release = try await holdConfirmation(of: fixture)

        let sheetA = try #require(await release())
        #expect(fixture.bridge.openableSheet(sheetA, over: nil, isEnabled: false) == nil)
    }

    /// Kartu A selesai atau percakapan berganti selama Konfirmasi: hasilnya tidak membuka sheet.
    @Test(arguments: [false, true])
    func lateConfirmationIsIgnoredWhenTheCardStopsWaiting(isConversationChanged: Bool) async throws {
        let fixture = twoCards(confirmation: "Konfirmasi")
        let release = try await holdConfirmation(of: fixture)
        let sheetA = try #require(await release())
        stopWaiting(fixture.bridge, isConversationChanged: isConversationChanged)

        #expect(fixture.bridge.openableSheet(sheetA, over: nil, isEnabled: true) == nil)
    }

    /// Sesi habis atau pesan A mendapat `success-id` selama `prepare` tanpa konfirmasi: validasi tidak dijalankan.
    @Test(arguments: [false, true])
    func validationIsSkippedWhenTheCardStopsDuringPrepare(isSessionExpired: Bool) async throws {
        let fixture = twoCards(confirmation: nil)
        let release = try await holdConfirmation(of: fixture)
        stop(fixture.bridge, isSessionExpired: isSessionExpired)

        #expect(await release() == nil)
        #expect(!fixture.service.calls.contains("validatePurchase"))
        #expect(fixture.service.presentedErrorCount == 0)
    }

    /// Validasi gagal setelah sesi habis atau pesan A selesai: error yang datang belakangan tidak ditampilkan host.
    @Test(arguments: [false, true])
    func lateValidationErrorIsNotPresented(isSessionExpired: Bool) async throws {
        let fixture = twoCards(confirmation: "Konfirmasi")
        let flow = try #require(fixture.bridge.mutualFunds["a"])
        let release = try await holdConfirmation(of: fixture)
        try #require(await release() == .mutualFundConfirmation(messageID: "a"))
        var held: [CheckedContinuation<Void, Never>] = []
        fixture.service.validationPurchaseError = URLError(.timedOut)
        fixture.service.beforeValidatePurchase = { await withCheckedContinuation { held.append($0) } }
        let validation = Task { await flow.acceptConfirmation() }
        await waitUntil { held.count == 1 }
        stop(fixture.bridge, isSessionExpired: isSessionExpired)
        held.forEach { $0.resume() }

        #expect(await validation.value == false)
        #expect(fixture.service.presentedErrorCount == 0)
    }
}

// MARK: - Helpers

private extension TanyaAIBridgeSheetTests {
    func twoCards(confirmation: String?) -> MutualFundBridgeFixture {
        let transport = FakeChatTransport()
        let service = MutualFundServiceDouble()
        service.prepareConfirmation = confirmation
        let bridge = TanyaAIBridge(transport: transport, hostServices: HostServicesDouble(mutualFund: service))
        bridge.replaceOrMerge([], conversationID: "chat")
        bridge.apply(.message(message(id: "a", seq: 1)))
        bridge.apply(.message(message(id: "b", seq: 2)))
        return MutualFundBridgeFixture(transport: transport, service: service, bridge: bridge)
    }

    /// Form kartu A diisi lalu Konfirmasi tertahan di host; closure melepasnya lalu mengembalikan sheet hasilnya.
    func holdConfirmation(of fixture: MutualFundBridgeFixture) async throws -> () async -> ChatSheet? {
        let flow = try #require(fixture.bridge.mutualFunds["a"])
        try await MutualFundFlowFixture.fillPurchase(on: flow)
        var held: [CheckedContinuation<Void, Never>] = []
        fixture.service.beforePrepare = { await withCheckedContinuation { held.append($0) } }
        let confirmation = Task { await flow.prepare() }
        await waitUntil { held.count == 1 }
        try #require(held.count == 1)
        return {
            held.removeFirst().resume()
            guard let request = await confirmation.value else { return nil }
            return sheetA(request)
        }
    }

    /// Sama seperti pemetaan baris chat untuk hasil Konfirmasi.
    func sheetA(_ request: MutualFundSheetRequest) -> ChatSheet? {
        switch request {
        case .confirmation:
            return .mutualFundConfirmation(messageID: "a")
        case .pin:
            return .mutualFundPIN(messageID: "a")
        case .choices, .terms:
            return nil
        }
    }

    func stopWaiting(_ bridge: TanyaAIBridge, isConversationChanged: Bool) {
        guard !isConversationChanged else { return bridge.replaceOrMerge([], conversationID: "next") }
        bridge.apply(.message(message(id: "a", seq: 1).receipted(successID: "fund-1")))
    }

    /// Kartu A berhenti menunggu transaksi karena sesi habis atau pesannya sudah punya `success-id`.
    func stop(_ bridge: TanyaAIBridge, isSessionExpired: Bool) {
        guard !isSessionExpired else { return bridge.expireSession() }
        stopWaiting(bridge, isConversationChanged: false)
    }

    func message(id: String, seq: Int) -> ChatMessage {
        ChatMessage(id: id, seq: seq, author: .assistant, text: "Reksa dana", status: .active, intent: .mutualFund)
    }
}
