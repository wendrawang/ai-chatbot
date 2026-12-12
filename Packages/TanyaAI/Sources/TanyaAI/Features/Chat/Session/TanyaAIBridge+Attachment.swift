//
//  TanyaAIBridge+Attachment.swift
//  TanyaAI
//
//  Created by Wendra on 27/11/26.
//

import Foundation

extension TanyaAIBridge {
    /// Sesi agen tempat lampiran boleh dipilih: dilayani agen (`AGENT_ACTIVE`; bar sesi agen sudah tampil sejak
    /// sapaan otomatis selama antre) dan belum ditutup event penutup yang mendahului event `state`, halaman chat masih
    /// tampil (`run()` berjalan), bridge masih bisa mengirim, dan host mengaktifkan halaman (`isEnabled`). Nil =
    /// tombol + tidak tampil; picker yang sedang terbuka ditutup dan hasilnya yang datang terlambat dibuang
    /// (`ChatSheetModifier`).
    func attachmentSession(isEnabled: Bool) -> AgentSessionKey? {
        guard isEnabled, activeRunID != nil, isReady, conversationState == .agentActive, !isCurrentAgentSessionClosed
        else { return nil }
        return agentSessionKey
    }

    /// Lampiran pilihan nasabah selama dilayani agen. Kartu langsung tampil sebagai "sedang dikirim", lalu terkirim
    /// setelah ack tanpa menunggu salinan stream; gagal = kartu gagal yang bisa dikirim ulang. Tidak memakai turn
    /// lock karena selama dilayani agen tidak ada `turn_end`.
    /// Nil = ditolak dan salinan file langsung dibuang: `session` asal picker bukan sesi tempat lampiran boleh dipilih
    /// saat ini (`attachmentSession`), mis. belum tersambung, percakapan berganti selama file disalin, sesi agen sudah
    /// ditutup event penutup walau event `state` belum datang, halaman chat sudah ditutup, atau host menonaktifkan
    /// halaman. Task selesai setelah respons diproses; upload menunggu giliran (lihat `enqueueUpload`).
    /// Salinannya dipindah ke `attachmentFolder`, jadi ikut terhapus bersama bridge; gagal dipindah = dibuang.
    @discardableResult
    func sendAttachment(_ picked: ChatAttachmentFile, from session: AgentSessionKey) -> Task<Void, Never>? {
        guard let conversationID, session == attachmentSession(isEnabled: isHostEnabled),
            let adopted = FileManager.default.adoptChatAttachment(picked.url, into: attachmentFolder)
        else {
            FileManager.default.discardChatAttachment(at: picked.url)
            return nil
        }
        let file = ChatAttachmentFile(url: adopted)
        let clientMessageID = UUID().uuidString
        let question = LocalQuestion(
            id: clientMessageID,
            attachment: file,
            afterSeq: latestKnownSeq,
            agentSession: agentSessionKey
        )
        localQuestions.append(question)
        latestSentQuestionID = clientMessageID
        return enqueueUpload(file, clientMessageID: clientMessageID, conversationID: conversationID)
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
        return enqueueUpload(file, clientMessageID: clientMessageID, conversationID: conversationID)
    }

    /// Salinan kiriman untuk daftar: "Coba lagi" hanya pada lampiran gagal yang masih bisa dikirim (lihat
    /// `isDeliverable`) dan selama host mengaktifkan halaman (`isEnabled`). Dihitung saat baris disusun, jadi kartu
    /// langsung berubah saat sesi agen berakhir atau koneksi ditutup tanpa state tambahan.
    func withRetryState(_ question: LocalQuestion, isEnabled: Bool) -> LocalQuestion {
        var question = question
        question.isRetryable = isEnabled && question.isFailed && isDeliverable(question)
        return question
    }

    /// Salinan lampiran yang tidak tampil lagi (mis. percakapan berganti) dibuang dari folder sementara. Daftarnya
    /// ditentukan di main actor, lalu file dihapus di background supaya ratusan file tidak menahan frame. Aman karena
    /// setiap salinan punya folder unik dan kartu yang sudah keluar dari daftar tidak kembali memakai URL-nya.
    /// TODO: Saat pesan lampiran dari stream sudah punya tampilan, salinan perlu dipetakan ke pesan itu supaya
    /// "Lihat Detail" tetap membuka file lokal tanpa mengunduh.
    func discardRemovedAttachments(previous: [LocalQuestion]) {
        let kept = Set(localQuestions.compactMap(\.attachment?.url))
        let removed = previous.compactMap(\.attachment?.url).filter { !kept.contains($0) }
        guard !removed.isEmpty else { return }
        Task.detached(priority: .utility) {
            removed.forEach(FileManager.default.discardChatAttachment(at:))
        }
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
    /// menonaktifkan halaman (`isHostEnabled`) atau halaman chat tempat upload diantrekan sudah ditutup (`runID` bukan
    /// `activeRunID` lagi): tanpa stream, perubahan sesi agen tidak lagi diterima. `connectionTask` yang sudah
    /// dibatalkan juga berarti halaman ditutup, karena `activeRunID` baru dikosongkan setelah callback host yang sedang
    /// ditunggu saat reconnect (`initialize`/`history`) selesai.
    func isDeliveryAllowed(_ clientMessageID: String, runID: UUID?) -> Bool {
        guard isHostEnabled, runID != nil, runID == activeRunID, connectionTask?.isCancelled == false,
            let question = localQuestions.first(where: { $0.id == clientMessageID })
        else { return false }
        return isDeliverable(question)
    }

    /// Satu upload pada satu waktu: kiriman berikutnya (juga "Coba lagi") menunggu yang sebelumnya selesai sebelum file
    /// di-encode, supaya base64 beberapa file besar tidak menumpuk di memori saat jaringan lambat. Kartunya tetap
    /// "Mengirim…" selama menunggu. Upload terikat ke halaman chat saat diantrekan (`activeRunID`); upload yang sudah
    /// berjalan dibiarkan selesai, yang belum mulai gagal bila halaman ditutup.
    func enqueueUpload(
        _ file: ChatAttachmentFile,
        clientMessageID: String,
        conversationID: String
    ) -> Task<Void, Never> {
        let previous = attachmentUpload
        let runID = activeRunID
        let upload = Task {
            await previous?.value
            await deliverAttachment(
                file,
                clientMessageID: clientMessageID,
                conversationID: conversationID,
                runID: runID
            )
        }
        attachmentUpload = upload
        return upload
    }

    /// Dicek saat giliran tiba dan lagi setelah encode, tepat sebelum request: sesi agen bisa berakhir atau berganti,
    /// koneksi ditutup, atau host menonaktifkan halaman selama menunggu atau selama file dibaca, dan lampiran tidak
    /// boleh sampai ke bot atau ke sesi lain. Tidak ada request = kartu gagal tanpa "Coba lagi" dan tanpa snackbar
    /// gagal kirim.
    func deliverAttachment(
        _ file: ChatAttachmentFile,
        clientMessageID: String,
        conversationID: String,
        runID: UUID?
    ) async {
        guard isDeliveryAllowed(clientMessageID, runID: runID) else {
            return updateQuestion(clientMessageID) { $0.isFailed = true }
        }
        do {
            let attachment = try await file.encodedForUpload()
            guard isDeliveryAllowed(clientMessageID, runID: runID) else {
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
