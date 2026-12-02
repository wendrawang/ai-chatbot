//
//  ChatSheet.swift
//  TanyaAI
//
//  Created by Wendra on 20/11/26.
//

/// Bottom sheet yang sedang tampil di halaman chat; satu pemasangan `.bottomSheet(item:)` untuk semua jenisnya. Nilai
/// lain membangun sheet baru seutuhnya.
enum ChatSheet: Hashable {
    /// Pilihan Galeri / File untuk sesi agen yang melayani saat tombol `+` diketuk.
    case attachment(AgentSessionKey)
    /// Konfirmasi End Session untuk antrean atau sesi yang tampil saat tombol diketuk.
    case leaveAgent(AgentSessionKey)

    case referenceLetterChoices(messageID: String, field: ReferenceLetterFieldID)
    case referenceLetterPIN(messageID: String)
    /// Pilihan jenis reksa dana untuk kartu milik pesan ini.
    case mutualFundCategory(messageID: String)

    var referenceLetterMessageID: String? {
        switch self {
        case .attachment, .leaveAgent, .mutualFundCategory:
            return nil
        case .referenceLetterChoices(let messageID, _), .referenceLetterPIN(let messageID):
            return messageID
        }
    }

    var mutualFundMessageID: String? {
        guard case .mutualFundCategory(let messageID) = self else { return nil }
        return messageID
    }
}
