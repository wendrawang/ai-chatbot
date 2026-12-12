//
//  TanyaAIBridgeAttachmentOrderTests.swift
//  TanyaAI
//
//  Created by Wendra on 12/12/26.
//

import Foundation
import Testing

@testable import TanyaAI

/// Kartu lampiran gagal tetap di posisi kirimnya di antara kartu live agent: kartu yang sudah tampil saat mengirim
/// tetap di atasnya, kartu sesi berakhir yang datang sesudahnya tetap di bawahnya.
@MainActor
@Suite(.serialized)
struct TanyaAIBridgeAttachmentOrderTests {
    /// Kiriman gagal dan kiriman terkirim yang ack-nya tanpa `seq` tidak pernah mendapat `seq`: kartu sampai posisi
    /// kirimnya tetap di atas, kartu sesudahnya (mis. sesi berakhir) di bawah, sedangkan kiriman yang masih dikirim
    /// tetap dianggap paling baru.
    @Test
    func failedQuestionKeepsItsPlaceAmongNotices() {
        let earlier = ChatMessage(id: "m-3", seq: 3, author: .assistant, text: "pesan", status: .active, intent: nil)
        var failed = LocalQuestion(id: "f", text: "Halo", afterSeq: 5)
        failed.isFailed = true
        var sent = LocalQuestion(id: "s", text: "Terkirim", afterSeq: 5)
        sent.isSent = true
        let pending = LocalQuestion(id: "p", text: "Halo lagi", afterSeq: 5)
        let items: [ChatListItem] = [
            .message(.message(earlier), isSpaced: false), .message(.local(failed), isSpaced: true),
            .message(.local(sent), isSpaced: true), .message(.local(pending), isSpaced: true)
        ]
        let notices = [LiveAgentNotice(kind: .joined, seq: 5), LiveAgentNotice(kind: .ended, seq: 8)]
        let ids = items.inserting(notices, isLeaveEnabled: true).map(\.id)
        #expect(
            ids == [
                .message("m-3"), .liveAgentNotice(5), .message("f"), .message("s"), .liveAgentNotice(8), .message("p")
            ])
    }

    @Test
    func failedCardStaysAboveTheSessionEndCard() async throws {
        let (transport, bridge) = await connectedBridge()
        defer { bridge.connectionTask?.cancel() }
        transport.emit(WireFixture.systemFrame(seq: 4, type: "agent_joined"))
        await waitUntil { !bridge.liveAgentNotices.isEmpty }
        transport.attachmentResult = .failure(URLError(.notConnectedToInternet))
        await bridge.sendAttachment(try pickedFile(named: "Slip.pdf"), from: bridge.agentSessionKey)?.value
        #expect(bridge.localQuestions.first?.afterSeq == 4, "kartu yang sudah tampil ikut menjadi posisi kirim")

        transport.emit(WireFixture.systemFrame(seq: 6, type: "agent_ended"))
        await waitUntil { bridge.liveAgentNotices.count == 2 }
        let items = bridge.listItems(isEnabled: true, isWelcomeAvailable: false, isContentInjected: false)
        let card = try #require(items.firstIndex { $0.id == .message(bridge.localQuestions[0].id) })
        let joined = try #require(items.firstIndex { $0.id == .liveAgentNotice(4) })
        let ended = try #require(items.firstIndex { $0.id == .liveAgentNotice(6) })
        #expect(joined < card)
        #expect(card < ended)
    }

    /// Event `state` yang mengembalikan percakapan ke bot bisa menutup sesi tanpa `agent_ended`; posisinya ikut menjadi
    /// posisi kirim, jadi kartu sesi selesai tetap di atas pertanyaan yang dikirim sesudahnya walau kirimannya gagal.
    @Test
    func closingStateEventCountsAsTheSendPosition() async {
        let (transport, bridge) = await connectedBridge()
        defer { bridge.connectionTask?.cancel() }
        transport.emit(WireFixture.stateFrame(seq: 6, state: "ASSISTANT_ACTIVE", previous: "AGENT_ACTIVE"))
        await waitUntil { bridge.conversationState == .assistantActive }
        transport.sendResult = .failure(URLError(.notConnectedToInternet))
        await bridge.send("Halo")?.value
        #expect(bridge.localQuestions.first?.isFailed == true)
        #expect(bridge.localQuestions.first?.afterSeq == 6)
    }
}

// MARK: - Helpers

private extension TanyaAIBridgeAttachmentOrderTests {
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
