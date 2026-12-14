//
//  TanyaAIBridge+Connection.swift
//  TanyaAI
//
//  Created by Wendra on 28/10/26.
//

import Foundation

extension TanyaAIBridge {
    /// Dijalankan `ChatScreen` lewat `.task` selama halaman tampil: init → history → SSE. Stream putus atau
    /// error yang bisa di-retry = jeda backoff lalu ulang dari init. Berhenti saat task dibatalkan (halaman
    /// ditutup), percakapan ditutup, sesi habis, atau error yang tidak bisa di-retry. Tiga yang terakhir final:
    /// `.task` yang jalan ulang saat halaman tampil lagi tidak menyambung, karena host sudah diberi tahu sekali.
    func run() async {
        let runID = UUID()
        activeRunID = runID
        defer {
            if activeRunID == runID { activeRunID = nil }
        }
        // Task terpisah agar sesi habis (mis. 401 saat kirim) bisa menutup stream yang sedang terbuka.
        let task = Task { await connectUntilStopped() }
        connectionTask = task
        await withTaskCancellationHandler {
            await task.value
        } onCancel: {
            task.cancel()
        }
    }
}

// MARK: - Connection

private extension TanyaAIBridge {
    func connectUntilStopped() async {
        var backoff = ChatBackoff()
        while !Task.isCancelled, !isConnectionFinal {
            let delay: TimeInterval
            do {
                guard try await connectOnce(onLive: { backoff.reset() }) else {
                    if connection != .expired {
                        connection = .closed
                    }
                    return
                }
                delay = backoff.nextDelay()
            } catch {
                guard !Task.isCancelled, let retryDelay = retryDelay(after: error, backoff: &backoff) else { return }
                delay = retryDelay
            }
            // Sesi habis atau halaman ditutup selama stream terbuka: status final tidak ditimpa.
            guard !Task.isCancelled, !isConnectionFinal else { return }
            connection = .connecting
            try? await sleep(delay)
        }
    }

    /// Init ulang ke percakapan yang sama selagi antre atau dilayani agen, tanpa jawaban bot (serah terima baru) dan
    /// tanpa event penutup setelah acuan antrean lama: sesi agen yang sama masih berjalan, jadi acuannya dipertahankan
    /// (mis. "Coba lagi" pada kartu lampiran gagal tetap ada). Acuan nil = sesi dimulai sebelum pesan pertama.
    func isContinuingAgentSession(_ previous: LiveAgentScope) -> Bool {
        guard previous.conversationID == conversationID, previous.state.isLiveAgent, conversationState.isLiveAgent
        else { return false }
        let start = previous.queueStartSeq ?? .min
        return lastAssistantSeq <= start && !isLiveAgentClosed(after: start)
    }

    /// Sesi habis (401) atau ditutup (gagal permanen, percakapan `CLOSED`): tidak berubah selama bridge hidup.
    var isConnectionFinal: Bool { connection == .expired || connection == .closed }

    /// Satu siklus. False = percakapan `CLOSED` (history tetap dimuat, stream tidak dibuka).
    /// True = stream berakhir normal dan perlu disambung ulang.
    /// Callback host (`initialize`/`history`) bisa selesai setelah task dibatalkan, mis. halaman ditutup lalu dibuka
    /// lagi dengan bridge yang sama: respons itu dibuang sebelum menyentuh state, agar tidak menimpa koneksi terbaru.
    func connectOnce(onLive: () -> Void) async throws -> Bool {
        let initData = try await transport.initialize()
        try Task.checkCancellation()
        let session = try JSONDecoder.wire.decode(WireEnvelope<WireInit>.self, from: initData).data
        let previousScope = liveAgentScope
        let isSameConversation = conversationID == nil || conversationID == session.conversationId
        let history = try await catchUpHistory(
            conversationID: session.conversationId, latestSeq: isSameConversation ? messages.latestSeq : nil
        )
        try Task.checkCancellation()
        replaceOrMerge(history, conversationID: session.conversationId)
        conversationState = session.state
        markQueueStart()
        if isContinuingAgentSession(previousScope) {
            queueStartSeq = previousScope.queueStartSeq
        }
        guard session.state != .closed else { return false }
        // Replay mulai setelah pesan/event terakhir yang diterima: event di antara history dan stream tidak
        // hilang, duplikat pesan digabung lewat `message_id`, `turn_end` yang sudah diproses tidak diulang.
        let lines = transport.events(conversationID: session.conversationId, lastEventID: lastEventID)
        var parser = ServerSentEventParser()
        for try await line in lines {
            if connection == .connecting {
                connection = .live
                onLive()
            }
            if let event = parser.consume(line) {
                receive(event)
            }
        }
        return true
    }

    /// Cursor replay hanya dari event yang tersimpan di outbox. `id:` typing bisa saja berada di depan seq
    /// tersimpan terakhir; bila dipakai sebagai `Last-Event-ID`, server melewati pesan dengan seq tersebut.
    func receive(_ event: ServerSentEvent) {
        if event.name != ChatWire.Event.typing, let seq = event.id.flatMap(Int.init) {
            eventCursor = max(eventCursor ?? seq, seq)
        }
        apply(ChatEvent(event))
    }

    /// Halaman terbaru dulu, lalu halaman lebih lama sampai bertemu `latestSeq` yang sudah ada di daftar.
    /// Daftar kosong (pertama dibuka) cukup satu halaman; halaman lebih lama dimuat saat paging (TODO).
    /// Cancellation dicek sebelum tiap request (halaman ditutup selama decode halaman sebelumnya tidak memicu request
    /// berikutnya) dan setelah respons tiba (respons untuk halaman yang sudah ditutup tidak di-decode). State tetap
    /// dijaga oleh pengecekan di `connectOnce`.
    func catchUpHistory(conversationID: String, latestSeq: Int?) async throws -> [ChatMessage] {
        var collected: [ChatMessage] = []
        var before: String?
        repeat {
            try Task.checkCancellation()
            let data = try await transport.history(
                conversationID: conversationID, before: before, limit: ChatWire.historyPageSize
            )
            try Task.checkCancellation()
            let page = try await ChatHistoryPage.decoded(from: data)
            collected += page.messages
            before = page.nextBefore
        } while before != nil && latestSeq.map { known in (collected.map(\.seq).min() ?? .min) > known } == true
        return collected
    }

    /// Nil = berhenti menyambung. 401 menyerahkan ke host; error lain yang `retryable:false` menutup percakapan
    /// dan diteruskan ke host lewat `onConnectionFailed`. Respons init atau history yang tidak terbaca
    /// (`DecodingError`) juga gagal permanen: bentuknya tidak membaik dengan mengulang, dan tanpa ini halaman
    /// loading tanpa akhir.
    func retryDelay(after error: Error, backoff: inout ChatBackoff) -> TimeInterval? {
        guard !(error is DecodingError) else {
            failConnection(error)
            return nil
        }
        guard case let .response(statusCode, body)? = error as? TanyaAITransportError else {
            return backoff.nextDelay()
        }
        let failure = try? JSONDecoder.wire.decode(WireError.self, from: body)
        guard failure?.isRetryable ?? ChatBackoff.isServerError(statusCode: statusCode) else {
            stopConnecting(after: error, statusCode: statusCode)
            return nil
        }
        return backoff.nextDelay(retryAfterMilliseconds: failure?.data?.retryAfterMs)
    }

    func stopConnecting(after error: Error, statusCode: Int) {
        guard !ChatBackoff.isUnauthorized(statusCode: statusCode) else { return expireSession() }
        failConnection(error)
    }
}

// MARK: - Connection failures

extension TanyaAIBridge {
    /// 401 = sesi habis; 404/410 = percakapan hilang, sama dengan gagal permanen saat menyambung.
    /// Gagal kirim lain cukup menjadi bubble gagal. TODO: Gagal stop lain (tanpa koneksi, 429) belum punya
    /// tampilan; sementara stop bisa ditekan lagi.
    /// `requestConversationID` = percakapan milik request; 404/410 dari percakapan yang sudah diganti init tidak
    /// menutup percakapan yang baru.
    func didFailRequest(_ error: Error, conversationID requestConversationID: String) {
        guard case let .response(statusCode, _)? = error as? TanyaAITransportError else { return }
        if ChatBackoff.isUnauthorized(statusCode: statusCode) {
            return expireSession()
        }
        guard ChatBackoff.isConversationGone(statusCode: statusCode), requestConversationID == conversationID
        else { return }
        failConnection(error)
    }

    /// Gagal permanen dari jalur mana pun: tutup stream yang terbuka, berhenti menyambung, dan beri tahu host
    /// sekali walau stream juga gagal dengan error yang sama.
    func failConnection(_ error: Error) {
        guard connection != .closed, connection != .expired else { return }
        connection = .closed
        connectionTask?.cancel()
        resetUserTyping()
        onConnectionFailed?(error)
    }

    /// Sesi OMNI habis (401) dari jalur mana pun: tutup stream yang terbuka, berhenti menyambung, dan beri tahu
    /// host sekali. Status ini final selama bridge hidup.
    func expireSession() {
        guard connection != .expired else { return }
        connection = .expired
        connectionTask?.cancel()
        resetUserTyping()
        onSessionExpired?()
    }

    /// Untuk request yang gagalnya tidak memengaruhi percakapan (`typing`, `success-id`): hanya 401 yang berarti.
    func expireSessionIfUnauthorized(_ error: Error) {
        guard case let .response(statusCode, _)? = error as? TanyaAITransportError,
            ChatBackoff.isUnauthorized(statusCode: statusCode)
        else { return }
        expireSession()
    }
}
