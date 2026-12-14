//
//  TanyaAIBridgeAttachmentSessionTests.swift
//  TanyaAI
//
//  Created by Wendra on 12/12/26.
//

import Foundation
import Testing

@testable import TanyaAI

/// Lampiran terikat ke sesi agen asalnya: file dari picker sesi lain tidak dikirim, reconnect ke sesi agen yang sama
/// tidak menghapus "Coba lagi", sedangkan sesi baru setelah serah terima bot tetap menghapusnya, dan respons reconnect
/// dari halaman yang sudah ditutup tidak membuka lagi lampiran.
@MainActor
@Suite(.serialized)
struct TanyaAIBridgeAttachmentSessionTests {
    /// Callback picker bisa selesai sebelum izinnya dicabut; sesi asalnya yang menentukan, bukan sesi saat tiba.
    @Test
    func pickFromAnotherSessionIsDiscarded() async throws {
        let (transport, bridge) = await connectedBridge()
        defer { bridge.connectionTask?.cancel() }
        let picked = try pickedFile(named: "Slip.pdf")
        let stale = AgentSessionKey(conversationID: "percakapan-lama", queueStartSeq: nil)
        #expect(bridge.sendAttachment(picked, from: stale) == nil)
        #expect(bridge.localQuestions.isEmpty)
        #expect(!FileManager.default.fileExists(atPath: picked.url.path))
        #expect(transport.attachmentClientMessageIDs.isEmpty)
    }

    /// Pilihan sebelum tersambung tidak punya sesi agen; salinannya langsung dibuang.
    @Test
    func pickBeforeConnectingIsDiscarded() throws {
        let bridge = TanyaAIBridge(transport: FakeChatTransport(), onSessionExpired: nil, sleep: { _ in })
        let picked = try pickedFile(named: "Slip.pdf")
        #expect(bridge.sendAttachment(picked, from: bridge.agentSessionKey) == nil)
        #expect(bridge.localQuestions.isEmpty)
        #expect(!FileManager.default.fileExists(atPath: picked.url.path))
    }

    /// Jaringan putus sebentar lalu init mengembalikan percakapan dan sesi agen yang sama: "Coba lagi" tetap ada.
    @Test
    func retryStaysAfterReconnectingToTheSameAgentSession() async throws {
        let (transport, bridge) = await connectedBridge(reconnectHistory: [agentMessage])
        defer { bridge.connectionTask?.cancel() }
        let card = try await failedCard(in: bridge, transport: transport)
        try await reconnect(bridge, transport: transport)
        #expect(bridge.withRetryState(card, isEnabled: true).isRetryable)
        #expect(bridge.retryAttachment(card.id) != nil)
    }

    /// Selama putus sesi berakhir dan bot menyerahkan ke sesi baru: kartu lama tidak dikirim ke sesi baru.
    @Test
    func retryEndsWhenANewAgentSessionStartedWhileDisconnected() async throws {
        let handover = WireFixture.message(seq: 6, direction: "assistant")
        let (transport, bridge) = await connectedBridge(reconnectHistory: [handover, agentMessage])
        defer { bridge.connectionTask?.cancel() }
        let card = try await failedCard(in: bridge, transport: transport)
        try await reconnect(bridge, transport: transport)
        #expect(!bridge.withRetryState(card, isEnabled: true).isRetryable)
        #expect(bridge.retryAttachment(card.id) == nil)
    }

    /// Halaman ditutup saat reconnect menunggu host, lalu dibuka lagi dengan bridge yang sama dan tersambung ke
    /// `ASSISTANT_ACTIVE`. Respons `AGENT_ACTIVE` lama yang datang belakangan tidak menimpa state terbaru.
    @Test(arguments: [false, true])
    func staleReconnectDoesNotReopenAttachments(isHistoryHeld: Bool) async throws {
        let (transport, bridge) = await connectedBridge()
        let closedPage = try #require(bridge.connectionTask)
        transport.isHoldingInit = !isHistoryHeld
        transport.isHoldingHistory = isHistoryHeld
        transport.drop()
        await waitUntil { transport.isInitHeld || transport.isHistoryHeld }
        closedPage.cancel()

        transport.initResults = [.success(WireFixture.initialize(state: "ASSISTANT_ACTIVE"))]
        let reopened = Task { await bridge.run() }
        defer { reopened.cancel() }
        await waitUntil { bridge.connection == .live && bridge.conversationState == .assistantActive }
        transport.releaseInit()
        transport.releaseHistory()
        await closedPage.value
        #expect(bridge.conversationState == .assistantActive)
        #expect(bridge.attachmentSession(isEnabled: true) == nil)
        #expect(bridge.connection == .live)
    }
}

// MARK: - Helpers

private extension TanyaAIBridgeAttachmentSessionTests {
    var agentMessage: String { WireFixture.message(seq: 4, direction: "agent") }

    /// Init kedua (reconnect) memberi percakapan yang sama dalam `AGENT_ACTIVE` dengan history `reconnectHistory`.
    func connectedBridge(reconnectHistory: [String] = []) async -> (FakeChatTransport, TanyaAIBridge) {
        let transport = FakeChatTransport()
        let initialize = WireFixture.initialize(state: "AGENT_ACTIVE")
        transport.initResults = [.success(initialize), .success(initialize)]
        transport.historyPages = [WireFixture.history([]), WireFixture.history(messages: reconnectHistory)]
        let bridge = TanyaAIBridge(transport: transport, onSessionExpired: nil, sleep: { _ in })
        Task { await bridge.run() }
        await waitUntil { bridge.connection == .live }
        return (transport, bridge)
    }

    /// Kartu gagal yang dikirim di awal sesi, lalu pesan agen seq 4 datang lewat stream.
    func failedCard(in bridge: TanyaAIBridge, transport: FakeChatTransport) async throws -> LocalQuestion {
        transport.attachmentResult = .failure(URLError(.notConnectedToInternet))
        await bridge.sendAttachment(try pickedFile(named: "Slip.pdf"), from: bridge.agentSessionKey)?.value
        transport.attachmentResult = .success(WireFixture.ack())
        transport.emit(WireFixture.messageFrame(seq: 4, direction: "agent"))
        await waitUntil { bridge.messages.count == 1 }
        let card = try #require(bridge.localQuestions.first)
        #expect(bridge.withRetryState(card, isEnabled: true).isRetryable)
        return card
    }

    func reconnect(_ bridge: TanyaAIBridge, transport: FakeChatTransport) async throws {
        transport.drop()
        await waitUntil { transport.calls.filter { $0 == "init" }.count == 2 && bridge.connection == .live }
        #expect(bridge.conversationState == .agentActive)
    }

    func pickedFile(named name: String) throws -> ChatAttachmentFile {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let file = folder.appendingPathComponent(name)
        try Data("isi lampiran".utf8).write(to: file)
        return ChatAttachmentFile(url: file)
    }
}
