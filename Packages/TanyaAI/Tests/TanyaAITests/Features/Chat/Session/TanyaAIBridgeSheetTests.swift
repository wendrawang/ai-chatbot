//
//  TanyaAIBridgeSheetTests.swift
//  TanyaAITests
//
//  Created by Wendra on 11/12/26.
//

import Testing

@testable import TanyaAI

/// Gerbang sheet dari kartu dengan nilai saat hasil Konfirmasi tiba: sheet kartu lain yang sedang tampil tidak
/// tertimpa, dan hasil untuk halaman nonaktif atau kartu yang tidak lagi menunggu transaksi diabaikan.
@MainActor
@Suite(.serialized)
struct TanyaAIBridgeSheetTests {
    /// Konfirmasi kartu A ditahan, pilihan kartu B dibuka, lalu jawaban A tiba: tips (atau PIN tanpa tips) milik A
    /// tidak menggantikan sheet B.
    @Test(arguments: [nil, "Tips"])
    func lateConfirmationKeepsAnotherCardSheet(tips: String?) async throws {
        let fixture = try await twoCards(tips: tips)
        let release = try await holdConfirmation(of: fixture)
        let choicesB = ChatSheet.mutualFundChoices(messageID: "b", field: .account)
        let shown = try #require(fixture.bridge.openableSheet(choicesB, over: nil, isEnabled: true))

        let sheetA = try #require(await release())
        #expect(fixture.bridge.openableSheet(sheetA, over: shown, isEnabled: true) == nil)
        #expect(fixture.bridge.openableSheet(sheetA, over: nil, isEnabled: true) == sheetA, "tanpa sheet lain = dibuka")
    }

    /// Host menonaktifkan halaman selama Konfirmasi berjalan: jawaban yang tiba belakangan tidak membuka sheet.
    @Test
    func lateConfirmationIsIgnoredOnADisabledPage() async throws {
        let fixture = try await twoCards(tips: "Tips")
        let release = try await holdConfirmation(of: fixture)

        let sheetA = try #require(await release())
        #expect(fixture.bridge.openableSheet(sheetA, over: nil, isEnabled: false) == nil)
    }

    /// Kartu A selesai atau percakapan berganti selama Konfirmasi: hasilnya tidak membuka sheet.
    @Test(arguments: [false, true])
    func lateConfirmationIsIgnoredWhenTheCardStopsWaiting(isConversationChanged: Bool) async throws {
        let fixture = try await twoCards(tips: "Tips")
        let release = try await holdConfirmation(of: fixture)
        let sheetA = try #require(await release())
        stopWaiting(fixture.bridge, isConversationChanged: isConversationChanged)

        #expect(fixture.bridge.openableSheet(sheetA, over: nil, isEnabled: true) == nil)
    }
}

// MARK: - Helpers

private extension TanyaAIBridgeSheetTests {
    func twoCards(tips: String?) async throws -> MutualFundBridgeFixture {
        let transport = FakeChatTransport()
        let service = MutualFundServiceDouble()
        service.prepareTips = tips
        let bridge = TanyaAIBridge(transport: transport, hostServices: HostServicesDouble(mutualFund: service))
        bridge.replaceOrMerge([], conversationID: "chat")
        bridge.apply(.message(message(id: "a", seq: 1)))
        bridge.apply(.message(message(id: "b", seq: 2)))
        try await MutualFundFlowFixture.fillPurchase(on: try #require(bridge.mutualFunds["a"]))
        return MutualFundBridgeFixture(transport: transport, service: service, bridge: bridge)
    }

    /// Konfirmasi kartu A berjalan dan tertahan di host; closure melepasnya lalu mengembalikan sheet hasilnya.
    func holdConfirmation(of fixture: MutualFundBridgeFixture) async throws -> () async -> ChatSheet? {
        let flow = try #require(fixture.bridge.mutualFunds["a"])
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
        case .tips:
            return .mutualFundTips(messageID: "a")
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

    func message(id: String, seq: Int) -> ChatMessage {
        ChatMessage(id: id, seq: seq, author: .assistant, text: "Reksa dana", status: .active, intent: .mutualFund)
    }
}
