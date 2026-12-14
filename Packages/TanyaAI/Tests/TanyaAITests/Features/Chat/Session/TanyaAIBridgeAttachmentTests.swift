//
//  TanyaAIBridgeAttachmentTests.swift
//  TanyaAI
//
//  Created by Wendra on 27/11/26.
//

import Foundation
import Testing

@testable import TanyaAI

/// Lampiran selama dilayani agen: kartu tampil saat itu juga, terkirim setelah ack tanpa menunggu stream, gagal bisa
/// dikirim ulang dengan id yang sama, dan salinan lokal tidak tertinggal di perangkat.
@MainActor
@Suite(.serialized)
struct TanyaAIBridgeAttachmentTests {
    @Test
    func cardShowsAtOnceAndIsSentAfterTheAck() async throws {
        let (transport, bridge) = await connectedBridge()
        defer { bridge.connectionTask?.cancel() }
        let delivery = bridge.sendAttachment(try pickedFile(named: "Slip.pdf"), from: bridge.agentSessionKey)
        let card = try #require(bridge.localQuestions.first)
        #expect(card.isSending, "tampil sebelum ack")
        #expect(card.attachment?.name == "Slip.pdf")
        #expect(bridge.latestSentQuestionID == card.id)
        #expect(!bridge.isAwaitingReply, "selama dilayani agen tidak ada turn lock")

        await delivery?.value
        #expect(bridge.localQuestions.first?.isSent == true)
        #expect(bridge.localQuestions.first?.seq == 2)
        let expected = TanyaAIAttachment(
            fileName: "Slip.pdf",
            mimeType: "application/pdf",
            base64Data: Data(content.utf8).base64EncodedString()
        )
        #expect(transport.lastAttachment == expected)
        #expect(transport.attachmentClientMessageIDs == [card.id])
    }

    @Test
    func failedCardIsRetriedWithTheSameID() async throws {
        let (transport, bridge) = await connectedBridge()
        defer { bridge.connectionTask?.cancel() }
        transport.attachmentResult = .failure(URLError(.notConnectedToInternet))
        await bridge.sendAttachment(try pickedFile(named: "KTP.jpg"), from: bridge.agentSessionKey)?.value
        let card = try #require(bridge.localQuestions.first)
        #expect(card.isFailed)
        #expect(bridge.connection == .live, "gagal kirim tidak memutus percakapan")

        transport.attachmentResult = .success(WireFixture.ack(seq: 5))
        let retry = bridge.retryAttachment(card.id)
        #expect(bridge.localQuestions.first?.isSending == true)
        await retry?.value
        #expect(bridge.localQuestions.map(\.id) == [card.id])
        #expect(bridge.localQuestions.first?.isSent == true)
        #expect(transport.attachmentClientMessageIDs == [card.id, card.id])
        #expect(bridge.retryAttachment(card.id) == nil, "kartu terkirim tidak dikirim ulang")
    }

    /// Setelah sesi agen asal berakhir, kartu gagal tidak lagi menawarkan "Coba lagi" dan tidak dikirim ke bot.
    @Test
    func failedCardIsNotRetriedAfterTheAgentSessionEnds() async throws {
        let (transport, bridge) = await connectedBridge()
        defer { bridge.connectionTask?.cancel() }
        transport.attachmentResult = .failure(URLError(.notConnectedToInternet))
        await bridge.sendAttachment(try pickedFile(named: "KTP.jpg"), from: bridge.agentSessionKey)?.value
        let card = try #require(bridge.localQuestions.first)
        #expect(localRow(in: bridge)?.isRetryable == true)

        transport.attachmentResult = .success(WireFixture.ack())
        transport.emit(WireFixture.stateFrame(seq: 3, state: "ASSISTANT_ACTIVE", previous: "AGENT_ACTIVE"))
        await waitUntil { bridge.conversationState == .assistantActive }
        #expect(localRow(in: bridge)?.isRetryable == false)
        #expect(bridge.retryAttachment(card.id) == nil)
        #expect(transport.attachmentClientMessageIDs == [card.id])
    }

    /// Sesi berakhir setelah "Coba lagi" diketuk tetapi sebelum upload dimulai (selama encode): request tidak dikirim
    /// dan kartu kembali gagal tanpa "Coba lagi".
    @Test
    func retryIsNotUploadedWhenTheSessionEndsBeforeTheRequest() async throws {
        let (transport, bridge) = await connectedBridge()
        defer { bridge.connectionTask?.cancel() }
        transport.attachmentResult = .failure(URLError(.notConnectedToInternet))
        await bridge.sendAttachment(try pickedFile(named: "KTP.jpg"), from: bridge.agentSessionKey)?.value
        let card = try #require(bridge.localQuestions.first)

        transport.attachmentResult = .success(WireFixture.ack())
        let retry = try #require(bridge.retryAttachment(card.id))
        bridge.conversationState = .assistantActive
        await retry.value
        #expect(transport.attachmentClientMessageIDs == [card.id])
        #expect(bridge.localQuestions.first?.isFailed == true)
        #expect(localRow(in: bridge)?.isRetryable == false)
    }

    /// Kiriman pertama juga dicek ulang: sesi berakhir selama encode = lampiran tidak sampai ke bot.
    @Test
    func firstSendIsNotUploadedWhenTheSessionEndsBeforeTheRequest() async throws {
        let (transport, bridge) = await connectedBridge()
        defer { bridge.connectionTask?.cancel() }
        let delivery = try #require(
            bridge.sendAttachment(try pickedFile(named: "Slip.pdf"), from: bridge.agentSessionKey))
        bridge.conversationState = .assistantActive
        await delivery.value
        #expect(transport.attachmentClientMessageIDs.isEmpty)
        #expect(bridge.localQuestions.first?.isFailed == true)
        #expect(localRow(in: bridge)?.isRetryable == false)
    }

    /// Sesi login habis atau koneksi ditutup permanen setelah kirim atau "Coba lagi" tetapi sebelum upload: state
    /// terakhir masih `AGENT_ACTIVE`, tetapi request tidak dikirim dan kartu gagal tanpa "Coba lagi".
    @Test
    func uploadDoesNotStartAfterTheSessionExpires() async throws {
        let (transport, bridge) = await connectedBridge()
        let delivery = try #require(
            bridge.sendAttachment(try pickedFile(named: "Slip.pdf"), from: bridge.agentSessionKey))
        bridge.expireSession()
        await delivery.value
        #expect(bridge.conversationState == .agentActive)
        #expect(transport.attachmentClientMessageIDs.isEmpty)
        #expect(localRow(in: bridge)?.isFailed == true)
        #expect(localRow(in: bridge)?.isRetryable == false)
    }

    @Test
    func retryDoesNotStartAfterTheConnectionCloses() async throws {
        let (transport, bridge) = await connectedBridge()
        transport.attachmentResult = .failure(URLError(.notConnectedToInternet))
        await bridge.sendAttachment(try pickedFile(named: "KTP.jpg"), from: bridge.agentSessionKey)?.value
        let card = try #require(bridge.localQuestions.first)

        transport.attachmentResult = .success(WireFixture.ack())
        let retry = try #require(bridge.retryAttachment(card.id))
        bridge.failConnection(URLError(.badServerResponse))
        await retry.value
        #expect(transport.attachmentClientMessageIDs == [card.id])
        #expect(localRow(in: bridge)?.isRetryable == false)
        #expect(bridge.retryAttachment(card.id) == nil)
    }

    /// Host menonaktifkan halaman (`isEnabled: false`): kartu gagal tanpa "Coba lagi".
    @Test
    func failedCardHasNoRetryWhileTheHostDisablesThePage() async throws {
        let (transport, bridge) = await connectedBridge()
        defer { bridge.connectionTask?.cancel() }
        transport.attachmentResult = .failure(URLError(.notConnectedToInternet))
        await bridge.sendAttachment(try pickedFile(named: "KTP.jpg"), from: bridge.agentSessionKey)?.value
        #expect(listedCard(in: bridge, isEnabled: true)?.isRetryable == true)
        #expect(listedCard(in: bridge, isEnabled: false)?.isRetryable == false)
    }

    /// Tombol + dan picker hanya selama dilayani agen, bridge siap, dan host mengaktifkan halaman.
    @Test
    func attachmentSessionNeedsAnEnabledReadyAgentSession() async throws {
        let (_, bridge) = await connectedBridge()
        #expect(bridge.attachmentSession(isEnabled: true) == bridge.agentSessionKey)
        #expect(bridge.attachmentSession(isEnabled: false) == nil, "host menonaktifkan halaman")

        bridge.conversationState = .assistantActive
        #expect(bridge.attachmentSession(isEnabled: true) == nil, "kembali ke bot")
        bridge.conversationState = .agentActive
        bridge.failConnection(URLError(.badServerResponse))
        #expect(bridge.attachmentSession(isEnabled: true) == nil, "koneksi ditutup")
    }

    /// Bentuk pesan lampiran di stream belum ada: salinan tanpa tampilan tidak menghapus kartu dari daftar.
    @Test
    func streamCopyWithoutAViewKeepsTheCard() async throws {
        let (transport, bridge) = await connectedBridge()
        defer { bridge.connectionTask?.cancel() }
        await bridge.sendAttachment(try pickedFile(named: "Slip.pdf"), from: bridge.agentSessionKey)?.value
        let card = try #require(bridge.localQuestions.first)
        let copy = WireFixture.message(seq: 2, direction: "user", clientMessageID: card.id)
            .replacingOccurrences(of: #""payload":"pesan 2""#, with: #""payload":{"url":"https://example.com/f"}"#)
        transport.emit(["id: 2", "event: message", "data: \(copy)", ""])
        await waitUntil { bridge.messages.count == 1 }
        #expect(bridge.localQuestions.map(\.id) == [card.id])
        #expect(bridge.rows.map(\.id) == [card.id, "m-2"])
    }

    /// Salinan pindah ke folder milik bridge; percakapan berganti membuang salinannya, dan bridge yang dilepas
    /// menghapus foldernya.
    @Test
    func copiesLeaveWithTheConversationAndTheBridge() async throws {
        let (_, bridge) = await connectedBridge()
        await bridge.sendAttachment(try pickedFile(named: "Slip.pdf"), from: bridge.agentSessionKey)?.value
        let copy = try #require(bridge.localQuestions.first?.attachment?.url)
        #expect(copy.path.hasPrefix(bridge.attachmentFolder.path))
        bridge.replaceOrMerge([], conversationID: "percakapan-lain")
        await waitUntil { !FileManager.default.fileExists(atPath: copy.path) }
        #expect(!FileManager.default.fileExists(atPath: copy.path))
        bridge.connectionTask?.cancel()

        var released: TanyaAIBridge? = TanyaAIBridge(transport: FakeChatTransport(), onSessionExpired: nil)
        let folder = try #require(released?.attachmentFolder)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        released = nil
        await waitUntil { !FileManager.default.fileExists(atPath: folder.path) }
        #expect(!FileManager.default.fileExists(atPath: folder.path))
    }
}

// MARK: - Helpers

private extension TanyaAIBridgeAttachmentTests {
    var content: String { "isi lampiran" }

    func connectedBridge() async -> (FakeChatTransport, TanyaAIBridge) {
        let transport = FakeChatTransport()
        transport.initResults = [.success(WireFixture.initialize(state: "AGENT_ACTIVE"))]
        let bridge = TanyaAIBridge(transport: transport, onSessionExpired: nil, sleep: { _ in })
        Task { await bridge.run() }
        await waitUntil { bridge.connection == .live }
        return (transport, bridge)
    }

    /// Kiriman lokal pertama seperti yang dirender daftar (status "Coba lagi" ikut dihitung).
    func localRow(in bridge: TanyaAIBridge) -> LocalQuestion? {
        bridge.rows.lazy.compactMap { row -> LocalQuestion? in
            guard case .local(let question) = row else { return nil }
            return question
        }.first
    }

    /// Kiriman lokal pertama seperti yang dikirim ke tabel untuk `isEnabled` host.
    func listedCard(in bridge: TanyaAIBridge, isEnabled: Bool) -> LocalQuestion? {
        let items = bridge.listItems(isEnabled: isEnabled, isWelcomeAvailable: false, isContentInjected: false)
        return items.lazy.compactMap { item -> LocalQuestion? in
            guard case .message(.local(let question), _) = item else { return nil }
            return question
        }.first
    }

    /// Salinan seperti hasil picker: satu folder unik per file di folder sementara.
    func pickedFile(named name: String) throws -> ChatAttachmentFile {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        try FileManager.default.createDirectory(at: folder, withIntermediateDirectories: true)
        let file = folder.appendingPathComponent(name)
        try Data(content.utf8).write(to: file)
        return ChatAttachmentFile(url: file)
    }
}
