//
//  FakeChatTransport.swift
//  TanyaAI
//
//  Created by Wendra on 28/10/26.
//

import Foundation

@testable import TanyaAI

/// Gateway tiruan. Init dan history diambil dari antrean (elemen terakhir dipakai ulang); setiap `events`
/// membuka stream baru yang diisi test lewat `emit`/`drop`, atau langsung dari `scriptedStreams`.
final class FakeChatTransport: TanyaAIChatTransport {
    var initResults: [Result<Data, Error>] = [.success(WireFixture.initialize())]
    /// True = respons `initialize` berikutnya ditahan sampai `releaseInit()`, tanpa menghiraukan cancellation seperti
    /// callback host.
    var isHoldingInit = false
    /// Sama dengan `isHoldingInit` untuk respons `history` berikutnya, sampai `releaseHistory()`.
    var isHoldingHistory = false
    var historyPages: [Data] = [WireFixture.history([])]
    /// Baris yang dikirim lalu stream ditutup dengan error koneksi; kosong = stream dibiarkan terbuka.
    var scriptedStreams: [[String]] = []
    var sendResult: Result<Data, Error> = .success(WireFixture.ack())
    var attachmentResult: Result<Data, Error> = .success(WireFixture.ack())
    /// True = upload lampiran berikutnya ditahan sampai `releaseAttachment()`.
    var isHoldingAttachment = false
    /// Lampiran terakhir yang dikirim beserta `client_msg_id`-nya.
    private(set) var lastAttachment: TanyaAIAttachment?
    private(set) var attachmentClientMessageIDs: [String] = []
    var cancelResult: Result<Data, Error> = .success(WireFixture.cancel(isCanceled: true))
    var leaveResult: Result<Data, Error> = .success(WireFixture.leave(isLeft: true))
    var successIDResult: Result<Data, Error> = .success(WireFixture.successID(isDeduplicated: false))
    var typingError: Error?
    /// `client_msg_id` kirim terakhir, untuk memancarkan pertanyaan yang sama dari stream.
    private(set) var lastClientMessageID: String?
    /// Dijalankan sebelum ack dikembalikan, mis. stream lebih cepat dari respons HTTP.
    var beforeAck: (() -> Void)?
    /// Dijalankan sebelum `success-id` dijawab, mis. untuk mengganti percakapan selama request berjalan.
    var beforeSuccessID: (() async -> Void)?
    /// True = respons kirim berikutnya ditahan sampai `releaseAck()` (respons yang datang terlambat).
    var isHoldingAck = false
    /// True = respons `typing`/`leave-agent`/`cancel` berikutnya ditahan sampai `releaseAck()`.
    var isHoldingTyping = false
    var isHoldingCancel = false
    var isHoldingLeave = false
    /// True = setiap respons `leave-agent` ditahan berurutan sampai `releaseLeave()` (request tumpang tindih).
    var isHoldingLeaves = false
    private(set) var calls: [String] = []
    /// Jumlah stream yang sudah ditutup (putus, selesai, atau dibatalkan pemakai).
    private(set) var closedStreams = 0
    private var continuation: AsyncThrowingStream<String, Error>.Continuation?
    private var heldAck: CheckedContinuation<Void, Never>?
    private var heldAttachment: CheckedContinuation<Void, Never>?
    private var heldInit: CheckedContinuation<Void, Never>?
    private var heldHistory: CheckedContinuation<Void, Never>?
    private var heldLeaves: [CheckedContinuation<Void, Never>] = []

    var isAckHeld: Bool { heldAck != nil }
    var isAttachmentHeld: Bool { heldAttachment != nil }
    var isInitHeld: Bool { heldInit != nil }
    var isHistoryHeld: Bool { heldHistory != nil }
    var heldLeaveCount: Int { heldLeaves.count }
    var typingCalls: [String] { calls.filter { $0.hasPrefix("typing:") } }

    func initialize() async throws -> Data {
        calls.append("init")
        let result = next(&initResults)
        if isHoldingInit {
            isHoldingInit = false
            await withCheckedContinuation { heldInit = $0 }
        }
        return try result.get()
    }

    func releaseInit() {
        heldInit?.resume()
        heldInit = nil
    }

    func history(conversationID: String, before: String?, limit: Int) async throws -> Data {
        calls.append("history:\(before ?? "latest")")
        let page = next(&historyPages)
        if isHoldingHistory {
            isHoldingHistory = false
            await withCheckedContinuation { heldHistory = $0 }
        }
        return page
    }

    func releaseHistory() {
        heldHistory?.resume()
        heldHistory = nil
    }

    func sendMessage(conversationID: String, clientMessageID: String, text: String) async throws -> Data {
        calls.append("send:\(text)")
        lastClientMessageID = clientMessageID
        let result = sendResult
        beforeAck?()
        if isHoldingAck {
            isHoldingAck = false
            await withCheckedContinuation { heldAck = $0 }
        }
        return try result.get()
    }

    func sendAttachment(
        conversationID: String,
        clientMessageID: String,
        attachment: TanyaAIAttachment
    ) async throws -> Data {
        calls.append("attachment:\(attachment.fileName)")
        lastAttachment = attachment
        attachmentClientMessageIDs.append(clientMessageID)
        let result = attachmentResult
        if isHoldingAttachment {
            isHoldingAttachment = false
            await withCheckedContinuation { heldAttachment = $0 }
        }
        return try result.get()
    }

    func releaseAttachment() {
        heldAttachment?.resume()
        heldAttachment = nil
    }

    func cancelTurn(conversationID: String) async throws -> Data {
        calls.append("cancel")
        let result = cancelResult
        if isHoldingCancel {
            isHoldingCancel = false
            await withCheckedContinuation { heldAck = $0 }
        }
        return try result.get()
    }

    func leaveAgent(conversationID: String) async throws -> Data {
        calls.append("leave")
        let result = leaveResult
        if isHoldingLeave {
            isHoldingLeave = false
            await withCheckedContinuation { heldAck = $0 }
        }
        if isHoldingLeaves {
            await withCheckedContinuation { heldLeaves.append($0) }
        }
        return try result.get()
    }

    func attachSuccessID(messageID: String, successID: String) async throws -> Data {
        calls.append("success:\(messageID):\(successID)")
        await beforeSuccessID?()
        return try successIDResult.get()
    }

    func sendTyping(conversationID: String, isTyping: Bool) async throws {
        calls.append("typing:\(isTyping)")
        if isHoldingTyping {
            isHoldingTyping = false
            await withCheckedContinuation { heldAck = $0 }
        }
        if let typingError {
            throw typingError
        }
    }

    /// Melepas respons yang ditahan: kirim, stop, `typing`, atau `leave-agent`.
    func releaseAck() {
        heldAck?.resume()
        heldAck = nil
    }

    func events(conversationID: String, lastEventID: String?) -> AsyncThrowingStream<String, Error> {
        calls.append("events:\(lastEventID ?? "none")")
        return AsyncThrowingStream { continuation in
            continuation.onTermination = { _ in self.closedStreams += 1 }
            // Gateway selalu membuka stream dengan komentar `: connected`.
            continuation.yield(": connected")
            guard self.scriptedStreams.isEmpty else {
                self.scriptedStreams.removeFirst().forEach { continuation.yield($0) }
                continuation.finish(throwing: URLError(.networkConnectionLost))
                return
            }
            self.continuation = continuation
        }
    }

    /// Melepas respons `leave-agent` tertua yang ditahan lewat `isHoldingLeaves`.
    func releaseLeave() {
        heldLeaves.removeFirst().resume()
    }

    /// Baris SSE ke stream yang sedang terbuka.
    func emit(_ lines: [String]) {
        lines.forEach { continuation?.yield($0) }
    }

    /// Koneksi putus di tengah stream.
    func drop() {
        continuation?.finish(throwing: URLError(.networkConnectionLost))
        continuation = nil
    }

    private func next<Element>(_ queue: inout [Element]) -> Element {
        queue.count > 1 ? queue.removeFirst() : queue[0]
    }
}
