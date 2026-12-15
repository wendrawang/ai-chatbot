//
//  TanyaAIBridge+MutualFund.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

/// Kartu reksa dana hanya dibuka untuk pesan bot `buy-mutual-funds` yang datang lewat stream selama halaman terbuka;
/// pesan dari history tampil sebagai kartu riwayat.
extension TanyaAIBridge {
    func mutualFund(for item: ChatListItem) -> MutualFundFlow? {
        guard case .message(.message(let message), _) = item else { return nil }
        return mutualFunds[message.id]
    }

    func isMutualFundEnabled(for item: ChatListItem) -> Bool {
        guard case .message(.message(let message), _) = item, message.intent == .mutualFund,
            message.author == .assistant, message.status == .active
        else { return false }
        return hostServices?.mutualFund != nil
    }

    func prepareMutualFund(for message: ChatMessage) {
        guard message.intent == .mutualFund, message.author == .assistant, message.status == .active,
            mutualFunds[message.id] == nil, !messages.contains(where: { $0.id == message.id }),
            let service = hostServices?.mutualFund
        else { return }
        let flow = MutualFundFlow(
            service: service,
            onDocumentFolder: { [weak self] in self?.attachmentFolder },
            onEligibleToTransact: { [weak self] sender in
                self?.didEligibleToTransact(sender, messageID: message.id) ?? false
            },
            onChange: { [weak self] sender, state in
                guard let self, self.mutualFunds[message.id] === sender else { return }
                self.mutualFundStates[.message(message.id)] = state
            }
        )
        mutualFunds[message.id] = flow
        mutualFundStates[.message(message.id)] = flow.state
        Task { await flow.start() }
    }

    /// Kartu dari pesan yang baru digabung (`incoming`, dari stream maupun history) yang sudah selesai (status bukan
    /// aktif atau punya `success-id`) tidak bisa transaksi lagi: data pembelian host-nya dilepas dan unduhan dokumen
    /// yang masih berjalan diabaikan, supaya kartu bukti transaksi tidak membuka QuickLook atau error. Hanya pesan baru
    /// yang diperiksa supaya pesan biasa tidak memindai seluruh riwayat; kartu yang masih menunggu PIN tidak tersentuh.
    func releaseFinishedMutualFunds(among incoming: [ChatMessage]) {
        incoming
            .filter { mutualFunds[$0.id] != nil && pendingMutualFund(messageID: $0.id) == nil }
            .compactMap { mutualFunds[$0.id] }
            .forEach { flow in
                flow.releasePurchaseData()
                flow.dropDocumentDownload()
            }
    }

    func resetMutualFunds() {
        mutualFunds.values.forEach { $0.detach() }
        mutualFunds.removeAll()
        mutualFundStates.removeAll()
    }

    /// Kartu yang masih menunggu PIN: pesannya aktif dan belum punya `success-id`.
    func pendingMutualFund(messageID: String) -> MutualFundFlow? {
        guard let flow = mutualFunds[messageID],
            messages.contains(where: { $0.id == messageID && $0.status == .active && $0.successID == nil })
        else { return nil }
        return flow
    }

    func isSubmittingMutualFund(messageID: String) -> Bool {
        guard let flow = mutualFunds[messageID] else { return false }
        return submittingMutualFunds[messageID] === flow
    }

    /// PIN pembelian ke host, lalu `success-id` ke gateway setelah ACK berhasil (sama seperti Surat Referensi). False =
    /// tidak dikirim (sudah berjalan, kartu sudah selesai, atau PIN ditolak). ACK gagal dilempar ke sheet PIN.
    func submitMutualFund(pin: String, messageID: String) async throws -> Bool {
        guard isReady, let flow = pendingMutualFund(messageID: messageID) else { return false }
        guard submittingMutualFunds[messageID] !== flow else { return false }
        submittingMutualFunds[messageID] = flow
        defer { finishMutualFundSubmit(flow, messageID: messageID) }

        let receipt: MutualFundReceipt?
        do {
            receipt = try await flow.submit(pin: pin)
        } catch {
            guard pendingMutualFund(messageID: messageID) === flow else { return false }
            throw error
        }
        guard let receipt, mutualFunds[messageID] === flow else { return false }
        // ACK sudah berhasil. Gagal memasang receipt gateway tidak mengulang pembelian.
        Task {
            guard mutualFunds[messageID] === flow else { return }
            try? await attachSuccessID(receipt.successID, toMessageID: messageID)
        }
        return true
    }
}

private extension TanyaAIBridge {
    /// Sesi masih siap dan kartu `flow` masih menunggu transaksi untuk pesan ini.
    func didEligibleToTransact(_ flow: MutualFundFlow, messageID: String) -> Bool {
        isReady && pendingMutualFund(messageID: messageID) === flow
    }

    /// Hanya melepas penanda milik flow ini; kartu baru dengan ID sama yang sedang kirim tetap terkunci.
    func finishMutualFundSubmit(_ flow: MutualFundFlow, messageID: String) {
        guard submittingMutualFunds[messageID] === flow else { return }
        submittingMutualFunds[messageID] = nil
    }
}
