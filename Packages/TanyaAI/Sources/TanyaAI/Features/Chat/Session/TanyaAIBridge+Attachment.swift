//
//  TanyaAIBridge+Attachment.swift
//  TanyaAI
//
//  Created by Wendra on 27/11/26.
//

import Foundation

extension TanyaAIBridge {
    /// Sesi agen tempat lampiran boleh dipilih: dilayani agen (`AGENT_ACTIVE`; bar sesi agen sudah tampil sejak
    /// sapaan otomatis selama antre) dan belum ditutup event penutup yang mendahului event `state`, bridge masih bisa
    /// mengirim, dan host mengaktifkan halaman (`isEnabled`). Nil =
    /// tombol + tidak tampil; picker yang sedang terbuka ditutup dan hasilnya yang datang terlambat dibuang
    /// (`ChatSheetModifier`).
    func attachmentSession(isEnabled: Bool) -> AgentSessionKey? {
        guard isEnabled, isReady, conversationState == .agentActive, !isCurrentAgentSessionClosed else { return nil }
        return agentSessionKey
    }

    /// Lampiran pilihan nasabah selama dilayani agen. Kartu langsung tampil sebagai "sedang dikirim", lalu terkirim
    /// setelah ack tanpa menunggu salinan stream; gagal = kartu gagal yang bisa dikirim ulang. Tidak memakai turn
    /// lock karena selama dilayani agen tidak ada `turn_end`.
    /// Nil = ditolak dan salinan file langsung dibuang: `session` asal picker bukan sesi tempat lampiran boleh dipilih
    /// saat ini (`attachmentSession`), mis. belum tersambung, percakapan berganti selama file disalin, sesi agen sudah
    /// ditutup event penutup walau event `state` belum datang, atau host menonaktifkan halaman. Task selesai setelah
    /// respons diproses.
    /// Salinannya dipindah ke `attachmentFolder`, jadi ikut terhapus saat halaman ditutup.
    @discardableResult
    func sendAttachment(_ picked: ChatAttachmentFile, from session: AgentSessionKey) -> Task<Void, Never>? {
        guard let conversationID, session == attachmentSession(isEnabled: isHostEnabled) else {
            FileManager.default.discardChatAttachment(at: picked.url)
            return nil
        }
        let file = ChatAttachmentFile(url: FileManager.default.adoptChatAttachment(picked.url, into: attachmentFolder))
        let clientMessageID = UUID().uuidString
        let question = LocalQuestion(
            id: clientMessageID,
            attachment: file,
            afterSeq: latestKnownSeq,
            agentSession: agentSessionKey
        )
        localQuestions.append(question)
        latestSentQuestionID = clientMessageID
        return Task {
            await deliverAttachment(file, clientMessageID: clientMessageID, conversationID: conversationID)
        }
    }

    /// "Coba lagi" pada kartu gagal: file dan `client_msg_id` yang sama, jadi posisi kartu tetap dan gateway bisa
    /// mengenali kiriman ganda. Nil = bukan kartu gagal, belum tersambung, koneksi sudah ditutup atau sesi login
    /// habis, atau sesi agen asalnya sudah berakhir atau berganti (lampiran tidak boleh terkirim ke bot atau ke sesi
    /// lain).
    @discardableResult
    func retryAttachment(_ clientMessageID: String) -> Task<Void, Never>? {
        guard let conversationID,
            let question = localQuestions.first(where: { $0.id == clientMessageID }), question.isFailed,
            isDeliverable(question), let file = question.attachment
        else { return nil }
        updateQuestion(clientMessageID) { $0.isFailed = false }
        return Task {
            await deliverAttachment(file, clientMessageID: clientMessageID, conversationID: conversationID)
        }
    }

    /// Salinan kiriman untuk daftar: "Coba lagi" hanya pada lampiran gagal yang masih bisa dikirim (lihat
    /// `isDeliverable`) dan selama host mengaktifkan halaman (`isEnabled`). Dihitung saat baris disusun, jadi kartu
    /// langsung berubah saat sesi agen berakhir atau koneksi ditutup tanpa state tambahan.
    func withRetryState(_ question: LocalQuestion, isEnabled: Bool) -> LocalQuestion {
        var question = question
        question.isRetryable = isEnabled && question.isFailed && isDeliverable(question)
        return question
    }

    /// Salinan lampiran yang tidak tampil lagi (mis. percakapan berganti) dibuang dari folder sementara.
    /// TODO: Saat pesan lampiran dari stream sudah punya tampilan, salinan perlu dipetakan ke pesan itu supaya
    /// "Lihat Detail" tetap membuka file lokal tanpa mengunduh.
    func discardRemovedAttachments(previous: [LocalQuestion]) {
        let kept = Set(localQuestions.compactMap(\.attachment?.url))
        previous.compactMap(\.attachment?.url)
            .filter { !kept.contains($0) }
            .forEach(FileManager.default.discardChatAttachment(at:))
    }
}

// MARK: - Delivery

private extension TanyaAIBridge {
    /// Bridge masih bisa mengirim (bukan koneksi ditutup permanen atau sesi login habis; state terakhir tetap
    /// `AGENT_ACTIVE` setelah keduanya) dan sesi agen asalnya masih melayani, termasuk belum ditutup event penutup
    /// yang datang sebelum event `state`. Sesi agen berakhir lalu antrean baru
    /// dimulai = sesi lain (`queueStartSeq` baru), jadi tidak kembali berlaku. Dipakai untuk "Coba lagi" dan
    /// pengecekan ulang tepat sebelum upload.
    func isDeliverable(_ question: LocalQuestion) -> Bool {
        isReady && conversationState == .agentActive && !isCurrentAgentSessionClosed
            && question.agentSession == agentSessionKey
    }

    /// Kartu yang sudah dilepas (percakapan berganti) juga tidak dikirim, begitu pula saat host baru saja
    /// menonaktifkan halaman (`isHostEnabled`).
    func isDeliveryAllowed(_ clientMessageID: String) -> Bool {
        guard isHostEnabled, let question = localQuestions.first(where: { $0.id == clientMessageID }) else {
            return false
        }
        return isDeliverable(question)
    }

    /// Dicek ulang setelah encode, tepat sebelum request: sesi agen bisa berakhir atau berganti, koneksi ditutup, atau
    /// host menonaktifkan halaman selama file dibaca, dan lampiran tidak boleh sampai ke bot atau ke sesi lain. Tidak
    /// ada request =
    /// kartu gagal tanpa "Coba lagi" dan tanpa snackbar gagal kirim.
    func deliverAttachment(_ file: ChatAttachmentFile, clientMessageID: String, conversationID: String) async {
        do {
            let attachment = try await file.encodedForUpload()
            guard isDeliveryAllowed(clientMessageID) else {
                updateQuestion(clientMessageID) { $0.isFailed = true }
                return
            }
            let data = try await transport.sendAttachment(
                conversationID: conversationID,
                clientMessageID: clientMessageID,
                attachment: attachment
            )
            let ack = try? JSONDecoder.wire.decode(WireEnvelope<WireSendAck>.self, from: data).data
            updateQuestion(clientMessageID) { question in
                question.seq = ack.flatMap { Int($0.seq) }
                question.isSent = true
            }
            removeDeliveredQuestions()
        } catch {
            updateQuestion(clientMessageID) { $0.isFailed = true }
            didFailRequest(error, conversationID: conversationID)
        }
    }
}
