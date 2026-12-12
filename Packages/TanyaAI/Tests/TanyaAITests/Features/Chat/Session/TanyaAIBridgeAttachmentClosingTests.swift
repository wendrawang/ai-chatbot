//
//  TanyaAIBridgeAttachmentClosingTests.swift
//  TanyaAI
//
//  Created by Wendra on 12/12/26.
//

import Foundation
import Testing

@testable import TanyaAI

/// Lampiran berhenti begitu syaratnya hilang walau belum tercermin di state lain: event penutup (mis. `agent_ended`)
/// yang datang sebelum event `state`, atau host yang menonaktifkan halaman selama file di-encode.
@MainActor
@Suite(.serialized)
struct TanyaAIBridgeAttachmentClosingTests {
    @Test
    func closingEventBeforeTheStateStopsAttachments() async throws {
        let (transport, bridge) = await connectedBridge()
        defer { bridge.connectionTask?.cancel() }
        transport.attachmentResult = .failure(URLError(.notConnectedToInternet))
        await bridge.sendAttachment(try pickedFile(named: "Slip.pdf"), from: bridge.agentSessionKey)?.value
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

    /// Host menonaktifkan halaman setelah file dipilih atau "Coba lagi" diketuk tetapi sebelum request: tidak ada
    /// upload dan kartu gagal. Setelah halaman aktif lagi, kartu bisa dikirim ulang.
    @Test
    func hostDisablingThePageStopsTheUpload() async throws {
        let (transport, bridge) = await connectedBridge()
        defer { bridge.connectionTask?.cancel() }
        let delivery = try #require(
            bridge.sendAttachment(try pickedFile(named: "Slip.pdf"), from: bridge.agentSessionKey))
        bridge.isHostEnabled = false
        await delivery.value
        let card = try #require(bridge.localQuestions.first)
        #expect(card.isFailed)
        #expect(transport.attachmentClientMessageIDs.isEmpty)

        let retry = try #require(bridge.retryAttachment(card.id))
        await retry.value
        #expect(transport.attachmentClientMessageIDs.isEmpty, "masih nonaktif")
        bridge.isHostEnabled = true
        await bridge.retryAttachment(card.id)?.value
        #expect(transport.attachmentClientMessageIDs == [card.id])
    }

    /// Hasil picker yang tiba setelah sesi ditutup event penutup (event `state` belum datang) atau setelah host
    /// menonaktifkan halaman langsung dibuang: tidak ada kartu "Gagal terkirim".
    @Test(arguments: [true, false])
    func pickAfterAttachmentsStopIsDiscarded(isClosedByEvent: Bool) async throws {
        let (transport, bridge) = await connectedBridge()
        defer { bridge.connectionTask?.cancel() }
        let session = bridge.agentSessionKey
        if isClosedByEvent {
            transport.emit(WireFixture.systemFrame(seq: 5, type: "agent_ended"))
            await waitUntil { !bridge.liveAgentNotices.isEmpty }
        }
        bridge.isHostEnabled = isClosedByEvent
        #expect(bridge.agentSessionKey == session)
        let picked = try pickedFile(named: "Slip.pdf")
        #expect(bridge.sendAttachment(picked, from: session) == nil)
        #expect(bridge.localQuestions.isEmpty)
        #expect(!FileManager.default.fileExists(atPath: picked.url.path))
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
