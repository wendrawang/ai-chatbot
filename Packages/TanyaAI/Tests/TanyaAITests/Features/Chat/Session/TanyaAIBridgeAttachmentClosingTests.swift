//
//  TanyaAIBridgeAttachmentClosingTests.swift
//  TanyaAI
//
//  Created by Wendra on 12/12/26.
//

import Foundation
import Testing

@testable import TanyaAI

/// Event penutup (mis. `agent_ended`) bisa datang sebelum event `state`. Saat itu bar sesi agen sudah hilang, jadi
/// tombol lampiran, "Coba lagi", dan upload juga berhenti walau `conversationState` masih `AGENT_ACTIVE`.
@MainActor
@Suite(.serialized)
struct TanyaAIBridgeAttachmentClosingTests {
    @Test
    func closingEventBeforeTheStateStopsAttachments() async throws {
        let (transport, bridge) = await connectedBridge()
        defer { bridge.connectionTask?.cancel() }
        transport.attachmentResult = .failure(URLError(.notConnectedToInternet))
        await bridge.sendAttachment(try pickedFile(named: "Slip.pdf"))?.value
        let card = try #require(bridge.localQuestions.first)
        #expect(bridge.attachmentSession(isEnabled: true) != nil)

        transport.attachmentResult = .success(WireFixture.ack())
        transport.emit(WireFixture.systemFrame(seq: 5, type: "agent_ended"))
        await waitUntil { !bridge.liveAgentNotices.isEmpty }
        #expect(bridge.conversationState == .agentActive, "event state belum datang")
        #expect(!bridge.isAgentSessionBannerVisible)
        #expect(bridge.attachmentSession(isEnabled: true) == nil)
        #expect(bridge.withRetryState(card, isEnabled: true).isRetryable == false)
        #expect(bridge.retryAttachment(card.id) == nil)
        #expect(transport.attachmentClientMessageIDs == [card.id])
    }
}

// MARK: - Helpers

private extension TanyaAIBridgeAttachmentClosingTests {
    func connectedBridge() async -> (FakeChatTransport, TanyaAIBridge) {
        let transport = FakeChatTransport()
        transport.initResults = [.success(WireFixture.initialize(state: "AGENT_ACTIVE"))]
        let bridge = TanyaAIBridge(transport: transport, onSessionExpired: nil, sleep: { _ in })
        Task { await bridge.run() }
        await waitUntil { bridge.connection == .live }
        return (transport, bridge)
    }

    func pickedFile(named name: String) throws -> ChatAttachmentFile {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let file = folder.appendingPathComponent(name)
        try Data("isi lampiran".utf8).write(to: file)
        return ChatAttachmentFile(url: file)
    }
}
