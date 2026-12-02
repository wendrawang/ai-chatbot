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
        case .referenceLetterChoices, .referenceLetterPIN, .mutualFundCategory:
            // Sheet intent mengikuti percakapan chat, bukan sesi live agent.
            return true
        }
    }

    /// Sheet milik kartu intent ditutup saat percakapan berganti, karena kartunya ikut dibuang.
    func afterConversationChange() -> ChatSheet? {
        guard referenceLetterMessageID == nil, mutualFundMessageID == nil else { return nil }
        return self
    }

    /// Respons success-id dari stream maupun history mengakhiri pilihan dan PIN untuk pesan pemiliknya.
    func afterReferenceLetterCompletion(in messages: [ChatMessage]) -> ChatSheet? {
        guard let id = referenceLetterMessageID else { return self }
        return messages.contains { $0.id == id && $0.successID != nil } ? nil : self
    }
}
