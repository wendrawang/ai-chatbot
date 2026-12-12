//
//  TanyaAIBridgeAttachmentResourceTests.swift
//  TanyaAI
//
//  Created by Wendra on 12/12/26.
//

import Foundation
import Testing

@testable import TanyaAI

/// Memori, lifecycle, dan main thread lampiran: satu upload pada satu waktu, hasil picker setelah halaman ditutup
/// dibuang, dan salinan yang keluar dari daftar dihapus di background tanpa menyentuh salinan yang masih tampil.
@MainActor
@Suite(.serialized)
struct TanyaAIBridgeAttachmentResourceTests {
    /// File kedua baru di-encode dan dikirim setelah upload pertama selesai; kartunya tetap "Mengirim…".
    @Test
    func uploadsRunOneAtATime() async throws {
        let (transport, bridge) = await connectedBridge()
        defer { bridge.connectionTask?.cancel() }
        transport.isHoldingAttachment = true
        let first = try #require(bridge.sendAttachment(try pickedFile(named: "Slip.pdf"), from: bridge.agentSessionKey))
        let second = try #require(bridge.sendAttachment(try pickedFile(named: "KTP.jpg"), from: bridge.agentSessionKey))
        await waitUntil { transport.isAttachmentHeld }
        let ids = bridge.localQuestions.map(\.id)
        #expect(transport.attachmentClientMessageIDs == Array(ids.prefix(1)))
        #expect(bridge.localQuestions.last?.isSending == true)

        transport.releaseAttachment()
        await first.value
        await second.value
        #expect(transport.attachmentClientMessageIDs == ids)
        #expect(bridge.localQuestions.allSatisfy { $0.isSent })
    }

    /// Halaman ditutup selama upload pertama tertahan: upload itu boleh selesai, tetapi yang masih mengantre tidak
    /// memulai request karena stream sudah berhenti; kartunya gagal.
    @Test
    func queuedUploadsStopWhenThePageCloses() async throws {
        let (transport, bridge) = await connectedBridge()
        transport.isHoldingAttachment = true
        let session = bridge.agentSessionKey
        let first = try #require(bridge.sendAttachment(try pickedFile(named: "Slip.pdf"), from: session))
        let second = try #require(bridge.sendAttachment(try pickedFile(named: "KTP.jpg"), from: session))
        let third = try #require(bridge.sendAttachment(try pickedFile(named: "NPWP.pdf"), from: session))
        await waitUntil { transport.isAttachmentHeld }
        bridge.connectionTask?.cancel()
        await waitUntil { bridge.activeRunID == nil }

        transport.releaseAttachment()
        await first.value
        await second.value
        await third.value
        #expect(transport.attachmentClientMessageIDs.count == 1)
        #expect(bridge.localQuestions.first?.isSent == true)
        #expect(bridge.localQuestions.dropFirst().allSatisfy { $0.isFailed })
    }

    /// Halaman ditutup saat reconnect masih menunggu `initialize` dari host: `activeRunID` belum dikosongkan karena
    /// callback host tidak menghiraukan cancellation, tetapi upload yang mengantre tetap tidak memulai request.
    @Test
    func queuedUploadsStopWhenThePageClosesDuringReconnect() async throws {
        let (transport, bridge) = await connectedBridge()
        transport.isHoldingAttachment = true
        let session = bridge.agentSessionKey
        let first = try #require(bridge.sendAttachment(try pickedFile(named: "Slip.pdf"), from: session))
        let second = try #require(bridge.sendAttachment(try pickedFile(named: "KTP.jpg"), from: session))
        let third = try #require(bridge.sendAttachment(try pickedFile(named: "NPWP.pdf"), from: session))
        await waitUntil { transport.isAttachmentHeld }
        transport.isHoldingInit = true
        transport.drop()
        await waitUntil { transport.isInitHeld }
        bridge.connectionTask?.cancel()
        #expect(bridge.activeRunID != nil)

        transport.releaseAttachment()
        await first.value
        await second.value
        await third.value
        #expect(transport.attachmentClientMessageIDs.count == 1)
        #expect(bridge.localQuestions.first?.isSent == true)
        #expect(bridge.localQuestions.dropFirst().allSatisfy { $0.isFailed })
        transport.releaseInit()
        await waitUntil { bridge.activeRunID == nil }
    }

    /// Callback picker yang tiba setelah halaman ditutup (`run()` dibatalkan) tidak mengirim apa pun dan salinannya
    /// dibuang.
    @Test
    func pickAfterThePageClosesIsDiscarded() async throws {
        let (transport, bridge) = await connectedBridge()
        let session = bridge.agentSessionKey
        bridge.connectionTask?.cancel()
        await waitUntil { bridge.activeRunID == nil }
        let picked = try pickedFile(named: "Slip.pdf")
        #expect(bridge.sendAttachment(picked, from: session) == nil)
        #expect(bridge.localQuestions.isEmpty)
        #expect(!FileManager.default.fileExists(atPath: picked.url.path))
        #expect(transport.attachmentClientMessageIDs.isEmpty)
    }

    /// Hanya salinan yang keluar dari daftar yang dihapus; salinan kartu yang masih tampil tetap ada.
    @Test
    func cleanupKeepsCopiesStillInTheList() async throws {
        let (_, bridge) = await connectedBridge()
        defer { bridge.connectionTask?.cancel() }
        await bridge.sendAttachment(try pickedFile(named: "Slip.pdf"), from: bridge.agentSessionKey)?.value
        let kept = try #require(bridge.localQuestions.first)
        let removed = LocalQuestion(
            id: "lama",
            attachment: try pickedFile(named: "KTP.jpg"),
            afterSeq: nil,
            agentSession: bridge.agentSessionKey
        )
        let removedURL = try #require(removed.attachment?.url)
        let keptURL = try #require(kept.attachment?.url)
        bridge.discardRemovedAttachments(previous: [kept, removed])
        await waitUntil { !FileManager.default.fileExists(atPath: removedURL.path) }
        #expect(!FileManager.default.fileExists(atPath: removedURL.path))
        #expect(FileManager.default.fileExists(atPath: keptURL.path))
    }
}

// MARK: - Helpers

private extension TanyaAIBridgeAttachmentResourceTests {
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
