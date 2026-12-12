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
    /// Pilihan jenis reksa dana, mata uang, atau sumber dana untuk kartu milik pesan ini.
    case mutualFundChoices(messageID: String, field: MutualFundChoiceField)
    case mutualFundTerms(messageID: String)
    /// Konfirmasi pembelian sebelum validasi.
    case mutualFundConfirmation(messageID: String)
    case mutualFundPIN(messageID: String)

    var referenceLetterMessageID: String? {
        switch self {
        case .attachment, .leaveAgent, .mutualFundChoices, .mutualFundTerms, .mutualFundConfirmation, .mutualFundPIN:
            return nil
        case .referenceLetterChoices(let messageID, _), .referenceLetterPIN(let messageID):
            return messageID
        }
    }

    var mutualFundMessageID: String? {
        switch self {
        case .attachment, .leaveAgent, .referenceLetterChoices, .referenceLetterPIN:
            return nil
        case .mutualFundChoices(let messageID, _), .mutualFundTerms(let messageID),
            .mutualFundConfirmation(let messageID),
            .mutualFundPIN(let messageID):
            return messageID
        }
    }
}
