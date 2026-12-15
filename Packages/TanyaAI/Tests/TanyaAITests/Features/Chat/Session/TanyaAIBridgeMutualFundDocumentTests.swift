//
//  TanyaAIBridgeMutualFundDocumentTests.swift
//  TanyaAITests
//
//  Created by Wendra on 15/12/26.
//

import Foundation
import Testing

@testable import TanyaAI

/// Dokumen produk lewat bridge: kartu yang selesai lewat stream atau history selama dokumennya diunduh tidak membuka
/// QuickLook atau error host di kartu bukti transaksi.
@MainActor
@Suite(.serialized)
struct TanyaAIBridgeMutualFundDocumentTests {
    @Test(arguments: [false, true], [false, true])
    func finishedCardIgnoresTheDocumentDownload(isFromHistory: Bool, isFailure: Bool) async throws {
        let fixture = try await openReview()
        let flow = try #require(fixture.bridge.mutualFunds["fresh"])
        if isFailure { fixture.service.downloadResult = .failure(URLError(.timedOut)) }
        fixture.service.beforeDownload = { finish(fixture.bridge, isFromHistory: isFromHistory) }
        let file = await flow.openDocument(MutualFundFixture.prospectus)

        #expect(fixture.bridge.pendingMutualFund(messageID: "fresh") == nil)
        #expect(file == nil)
        #expect(fixture.service.presentedErrorCount == 0)
        #expect(flow.downloadingDocumentID == nil)
    }

    /// Pesan lain masuk selama unduhan: kartu yang masih menunggu transaksi tetap membuka dokumennya.
    @Test
    func otherMessageKeepsTheDocumentDownload() async throws {
        let fixture = try await openReview()
        let flow = try #require(fixture.bridge.mutualFunds["fresh"])
        fixture.service.beforeDownload = {
            fixture.bridge.apply(
                .message(ChatMessage(id: "other", seq: 2, author: .assistant, text: "Halo", status: .active)))
        }

        #expect(await flow.openDocument(MutualFundFixture.prospectus) != nil)
    }
}

// MARK: - Helpers

private extension TanyaAIBridgeMutualFundDocumentTests {
    func openReview() async throws -> MutualFundBridgeFixture {
        let transport = FakeChatTransport()
        let service = MutualFundServiceDouble()
        let bridge = TanyaAIBridge(transport: transport, hostServices: HostServicesDouble(mutualFund: service))
        bridge.replaceOrMerge([], conversationID: "chat")
        bridge.apply(.message(message()))
        let flow = try #require(bridge.mutualFunds["fresh"])
        await flow.start()
        try await MutualFundFlowFixture.openReview(on: flow)
        return MutualFundBridgeFixture(transport: transport, service: service, bridge: bridge)
    }

    /// `success-id` kartu datang dari stream atau dari history setelah reconnect.
    func finish(_ bridge: TanyaAIBridge, isFromHistory: Bool) {
        let receipted = message().receipted(successID: "fund-1")
        guard !isFromHistory else { return bridge.replaceOrMerge([receipted], conversationID: "chat") }
        bridge.apply(.message(receipted))
    }

    func message() -> ChatMessage {
        ChatMessage(id: "fresh", seq: 1, author: .assistant, text: "Reksa dana", status: .active, intent: .mutualFund)
    }
}
