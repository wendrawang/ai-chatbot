//
//  ChatSheet+Session.swift
//  TanyaAI
//
//  Created by Wendra on 20/11/26.
//

extension ChatSheet {
    /// Sheet masih milik sesi yang tampil: lampiran ke sesi yang dilayani agen, konfirmasi End Session ke sesi yang
    /// barnya tampil. Nil = lampiran tidak tersedia atau bar tidak tampil.
    func isCurrent(attachmentSession: AgentSessionKey?, leaveSession: AgentSessionKey?) -> Bool {
        switch self {
        case .attachment(let session):
            return session == attachmentSession
        case .leaveAgent(let session):
            return session == leaveSession
        case .referenceLetterChoices, .referenceLetterPIN, .mutualFundChoices, .mutualFundTerms,
            .mutualFundConfirmation,
            .mutualFundPIN:
            // Sheet intent mengikuti percakapan chat, bukan sesi live agent.
            return true
        }
    }

    /// Sheet milik kartu intent ditutup saat percakapan berganti, karena kartunya ikut dibuang.
    func afterConversationChange() -> ChatSheet? {
        guard referenceLetterMessageID == nil, mutualFundMessageID == nil else { return nil }
        return self
    }

    /// Sheet yang boleh dibuka dari kartu: halaman aktif, bridge siap (mis. sesi belum kedaluwarsa), dan pesan pemilik
    /// belum selesai. Nil = tidak dibuka.
    func opened(isEnabled: Bool, isReady: Bool, messages: [ChatMessage]) -> ChatSheet? {
        guard isEnabled, isReady else { return nil }
        return afterIntentCompletion(in: messages)
    }

    /// Respons success-id dari stream maupun history mengakhiri sheet intent (pilihan, S&K, PIN) untuk pesan
    /// pemiliknya.
    func afterIntentCompletion(in messages: [ChatMessage]) -> ChatSheet? {
        guard let id = referenceLetterMessageID ?? mutualFundMessageID else { return self }
        return messages.contains { $0.id == id && $0.successID != nil } ? nil : self
    }
}
