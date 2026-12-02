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
        let flow = MutualFundFlow(service: service) { [weak self] sender, state in
            guard let self, self.mutualFunds[message.id] === sender else { return }
            self.mutualFundStates[.message(message.id)] = state
        }
        mutualFunds[message.id] = flow
        mutualFundStates[.message(message.id)] = flow.state
        Task { await flow.start() }
    }

    func resetMutualFunds() {
        mutualFunds.removeAll()
        mutualFundStates.removeAll()
    }
}
