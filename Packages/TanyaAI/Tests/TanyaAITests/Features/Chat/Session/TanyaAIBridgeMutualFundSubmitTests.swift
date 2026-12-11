//
//  TanyaAIBridgeMutualFundSubmitTests.swift
//  TanyaAITests
//
//  Created by Wendra on 2/12/26.
//

import Combine
import Foundation
import Testing

@testable import TanyaAI

/// PIN pembelian reksa dana lewat bridge: satu kiriman per kartu, `success-id` ke gateway setelah ACK, dan hasil
/// dibuang bila percakapan berganti.
@MainActor
@Suite(.serialized)
struct TanyaAIBridgeMutualFundSubmitTests {
    @Test
    func acceptedPINMarksTheGatewayMessage() async throws {
        let fixture = try await openPurchase()
        let isSent = try await fixture.bridge.submitMutualFund(pin: "123456", messageID: "fresh")

        #expect(isSent)
        await waitUntil { fixture.bridge.messages.first?.successID == "fund-1" }
        #expect(fixture.transport.calls.contains("success:fresh:fund-1"))
        let isAgain = try await fixture.bridge.submitMutualFund(pin: "123456", messageID: "fresh")
        #expect(!isAgain, "kartu yang sudah punya success-id tidak menunggu PIN lagi")
    }

    @Test
    func secondSubmitWhileRunningIsIgnored() async throws {
        let fixture = try await openPurchase()
        let service = fixture.service
        service.beforeSubmit = { [weak bridge = fixture.bridge] in
            #expect(bridge?.isSubmittingMutualFund(messageID: "fresh") == true)
            let duplicate = try? await bridge?.submitMutualFund(pin: "123456", messageID: "fresh")
            #expect(duplicate == false)
        }
        let isSent = try await fixture.bridge.submitMutualFund(pin: "123456", messageID: "fresh")

        #expect(isSent)
        #expect(service.submittedRequests.count == 1)
        #expect(!fixture.bridge.isSubmittingMutualFund(messageID: "fresh"))
    }

    @Test
    func pendingSubmitDoesNotLockReplacementCard() async throws {
        let fixture = try await openPurchase()
        let bridge = fixture.bridge
        var requests: [CheckedContinuation<Void, Never>] = []
        fixture.service.beforeSubmit = { await withCheckedContinuation { requests.append($0) } }
        defer { requests.forEach { $0.resume() } }

        let firstSubmit = Task { try await bridge.submitMutualFund(pin: "123456", messageID: "fresh") }
        await waitUntil { requests.count == 1 }
        try #require(requests.count == 1)
        #expect(bridge.isSubmittingMutualFund(messageID: "fresh"))

        bridge.replaceOrMerge([], conversationID: "next")
        bridge.apply(.message(message()))
        try await MutualFundFlowFixture.preparePurchase(on: try #require(bridge.mutualFunds["fresh"]))
        #expect(!bridge.isSubmittingMutualFund(messageID: "fresh"), "kartu baru dengan ID sama tidak ikut terkunci")
        let secondSubmit = Task { try await bridge.submitMutualFund(pin: "123456", messageID: "fresh") }
        await waitUntil { requests.count == 2 }
        try #require(requests.count == 2)

        requests.removeFirst().resume()
        let isFirstSent = try await firstSubmit.value
        #expect(!isFirstSent)
        #expect(bridge.isSubmittingMutualFund(messageID: "fresh"), "kiriman lama tidak melepas kunci kartu baru")

        requests.removeFirst().resume()
        let isSecondSent = try await secondSubmit.value
        #expect(isSecondSent)
        #expect(!bridge.isSubmittingMutualFund(messageID: "fresh"))
    }

    @Test
    func wrongPINDoesNotMarkTheMessage() async throws {
        let fixture = try await openPurchase()
        let service = fixture.service
        service.submitResult = .failure(MutualFundSubmissionError.pinVerification(message: nil))
        let isSent = try await fixture.bridge.submitMutualFund(pin: "123456", messageID: "fresh")

        #expect(!isSent)
        #expect(!fixture.transport.calls.contains { $0.hasPrefix("success:") })
    }

    @Test(arguments: [false, true])
    func changingConversationDuringSubmitDropsResult(isAckFailure: Bool) async throws {
        let fixture = try await openPurchase()
        let service = fixture.service
        service.beforeSubmit = { [weak bridge = fixture.bridge] in
            bridge?.replaceOrMerge([], conversationID: "next")
        }
        if isAckFailure {
            service.submitResult = .failure(MutualFundSubmissionError.acknowledgement(message: nil))
        }
        let isSent = try await fixture.bridge.submitMutualFund(pin: "123456", messageID: "fresh")

        #expect(!isSent)
        #expect(fixture.bridge.mutualFunds.isEmpty)
        #expect(!fixture.transport.calls.contains("success:fresh:fund-1"))
    }

    /// Percakapan berganti saat host memeriksa pembelian: kartu lama tidak membuka PIN dan tidak memunculkan error host
    /// di percakapan baru.
    @Test(arguments: [false, true])
    func conversationChangeDuringPreparationEndsTheOldCard(isPrepareFailure: Bool) async throws {
        let fixture = try await openPurchase()
        let flow = try #require(fixture.bridge.mutualFunds["fresh"])
        fixture.service.beforePrepare = { [weak bridge = fixture.bridge] in
            bridge?.replaceOrMerge([], conversationID: "next")
        }
        if isPrepareFailure {
            fixture.service.prepareError = URLError(.badServerResponse)
        }
        let isReady = await flow.prepare() == .pin

        #expect(!isReady)
        #expect(fixture.service.presentedErrorCount == 0)
    }

    /// Pesan kartu selesai lewat stream atau history (bukan ACK lokal): data pembelian host dilepas.
    @Test(arguments: [false, true])
    func finishedCardReleasesThePurchaseData(isFromHistory: Bool) async throws {
        let fixture = try await openPurchase()
        let flow = try #require(fixture.bridge.mutualFunds["fresh"])
        finish(fixture.bridge, isFromHistory: isFromHistory)

        #expect(flow.accountContexts.isEmpty)
        #expect(flow.termsContext == nil)
        #expect(flow.preparedPurchase == nil)
    }

    /// Pesan lain masuk saat kartu masih menunggu PIN: data pembelian tetap ada untuk PIN.
    @Test
    func pendingCardKeepsThePurchaseData() async throws {
        let fixture = try await openPurchase()
        let flow = try #require(fixture.bridge.mutualFunds["fresh"])
        fixture.bridge.apply(
            .message(ChatMessage(id: "other", seq: 2, author: .assistant, text: "Halo", status: .active)))

        #expect(!flow.accountContexts.isEmpty)
        #expect(flow.termsContext != nil)
        #expect(flow.preparedPurchase != nil)
    }

    /// Kartu yang datanya sudah dilepas tidak diumumkan berubah lagi setiap pesan biasa masuk.
    @Test
    func releasedCardStaysQuietOnLaterMessages() async throws {
        let fixture = try await openPurchase()
        let flow = try #require(fixture.bridge.mutualFunds["fresh"])
        finish(fixture.bridge, isFromHistory: false)
        var changeCount = 0
        let observer = flow.objectWillChange.sink { changeCount += 1 }
        defer { observer.cancel() }
        for seq in 2...101 {
            let text = "Pesan \(seq)"
            fixture.bridge.apply(
                .message(ChatMessage(id: text, seq: seq, author: .assistant, text: text, status: .active)))
        }
        fixture.bridge.replaceOrMerge([message().receipted(successID: "fund-1")], conversationID: "chat")

        #expect(changeCount == 0)
    }

    @Test
    func missingCardIsNotSubmitted() async throws {
        let fixture = makeBridge()
        let isSent = try await fixture.bridge.submitMutualFund(pin: "123456", messageID: "unknown")

        #expect(!isSent)
    }

    @Test
    func receiptActionOpensTheHostDeeplink() throws {
        let fixture = makeBridge()
        let service = fixture.service
        let item = ChatListItem.message(.message(message()), isSpaced: false)
        fixture.bridge.intentCards(for: item, isEnabled: true).openMutualFundReceipt("fund-1")

        #expect(service.openedReceipts == ["fund-1"])
    }
}

// MARK: - Helpers

private extension TanyaAIBridgeMutualFundSubmitTests {
    func makeBridge() -> MutualFundBridgeFixture {
        let transport = FakeChatTransport()
        let service = MutualFundServiceDouble()
        let bridge = TanyaAIBridge(transport: transport, hostServices: HostServicesDouble(mutualFund: service))
        return MutualFundBridgeFixture(transport: transport, service: service, bridge: bridge)
    }

    func openPurchase() async throws -> MutualFundBridgeFixture {
        let fixture = makeBridge()
        fixture.bridge.replaceOrMerge([], conversationID: "chat")
        fixture.bridge.apply(.message(message()))
        let flow = try #require(fixture.bridge.mutualFunds["fresh"])
        try await MutualFundFlowFixture.preparePurchase(on: flow)
        return fixture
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
