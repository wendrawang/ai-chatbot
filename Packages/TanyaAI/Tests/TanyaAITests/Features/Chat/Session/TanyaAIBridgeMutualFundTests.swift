//
//  TanyaAIBridgeMutualFundTests.swift
//  TanyaAITests
//
//  Created by Wendra on 2/12/26.
//

import Foundation
import Testing

@testable import TanyaAI

/// Kartu reksa dana hanya untuk pesan bot `buy-mutual-funds` baru dari stream; history menjadi kartu riwayat, dan
/// percakapan baru membuang kartu lama.
@MainActor
@Suite(.serialized)
struct TanyaAIBridgeMutualFundTests {
    @Test
    func newStreamMessageStartsOneCard() async throws {
        let service = MutualFundServiceDouble()
        let bridge = makeBridge(service)
        bridge.replaceOrMerge([], conversationID: "chat")
        let fresh = message(id: "fresh", seq: 1)
        bridge.apply(.message(fresh))
        bridge.apply(.message(fresh))

        let flow = try #require(bridge.mutualFunds[fresh.id])
        await waitUntil { flow.state.catalog.products.value != nil }
        #expect(service.calls.filter { $0 == "validate" }.count == 1)
        #expect(bridge.mutualFundStates[.message(fresh.id)] == flow.state)
        let item = ChatListItem.message(.message(fresh), isSpaced: false)
        #expect(bridge.isMutualFundEnabled(for: item))
        #expect(bridge.intentCards(for: item, isEnabled: false).mutualFund === flow)
    }

    @Test
    func historyMessageShowsTheHistoryCardOnly() {
        let service = MutualFundServiceDouble()
        let bridge = makeBridge(service)
        let history = message(id: "history", seq: 1)
        bridge.replaceOrMerge([history], conversationID: "chat")
        bridge.apply(.message(history))

        let item = ChatListItem.message(.message(history), isSpaced: false)
        #expect(bridge.mutualFunds.isEmpty)
        #expect(bridge.isMutualFundEnabled(for: item))
        #expect(bridge.mutualFund(for: item) == nil)
        #expect(service.calls.isEmpty)
    }

    @Test
    func otherMessagesAndMissingServiceDoNotOpenACard() {
        let bridge = TanyaAIBridge(transport: FakeChatTransport(), hostServices: HostServicesDouble())
        let fresh = message(id: "fresh", seq: 1)
        let ordinary = ChatMessage(id: "ordinary", seq: 2, author: .assistant, text: "Halo", status: .active)
        bridge.apply(.message(fresh))
        bridge.apply(.message(ordinary))

        #expect(bridge.mutualFunds.isEmpty)
        #expect(!bridge.isMutualFundEnabled(for: .message(.message(fresh), isSpaced: false)))
        #expect(!bridge.isMutualFundEnabled(for: .message(.message(ordinary), isSpaced: false)))
    }

    @Test
    func failedValidationIsPublishedSoTheRowShrinks() async throws {
        let service = MutualFundServiceDouble()
        service.validationError = URLError(.badServerResponse)
        let bridge = makeBridge(service)
        bridge.apply(.message(message(id: "fresh", seq: 1)))

        await waitUntil { bridge.mutualFundStates[.message("fresh")]?.stage == .hidden }
    }

    @Test
    func newConversationDropsOldCards() throws {
        let bridge = makeBridge(MutualFundServiceDouble())
        bridge.replaceOrMerge([], conversationID: "chat")
        bridge.apply(.message(message(id: "fresh", seq: 1)))
        let flow = try #require(bridge.mutualFunds["fresh"])
        bridge.replaceOrMerge([], conversationID: "next")

        #expect(bridge.mutualFunds.isEmpty)
        #expect(bridge.mutualFundStates.isEmpty)
        flow.selectCurrency("USD")
        #expect(bridge.mutualFundStates.isEmpty)
    }
}

// MARK: - Helpers

private extension TanyaAIBridgeMutualFundTests {
    func makeBridge(_ service: MutualFundServiceDouble) -> TanyaAIBridge {
        TanyaAIBridge(transport: FakeChatTransport(), hostServices: HostServicesDouble(mutualFund: service))
    }

    func message(id: String, seq: Int) -> ChatMessage {
        ChatMessage(id: id, seq: seq, author: .assistant, text: "Reksa dana", status: .active, intent: .mutualFund)
    }
}
