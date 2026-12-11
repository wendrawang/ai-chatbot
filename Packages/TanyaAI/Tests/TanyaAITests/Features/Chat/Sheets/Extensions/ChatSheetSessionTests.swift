//
//  ChatSheetSessionTests.swift
//  TanyaAITests
//
//  Created by Wendra on 20/11/26.
//

import Testing

@testable import TanyaAI

/// Sheet lampiran dan konfirmasi End Session hanya berlaku untuk sesi agen tempat keduanya dibuka.
struct ChatSheetSessionTests {
    private let sessionA = AgentSessionKey(conversationID: "a", queueStartSeq: 4)
    private let sessionB = AgentSessionKey(conversationID: "b", queueStartSeq: 4)

    @Test
    func anAttachmentSheetFollowsTheServingSession() {
        let sheet = ChatSheet.attachment(sessionA)
        #expect(sheet.isCurrent(attachmentSession: sessionA, leaveSession: sessionA))
        #expect(!sheet.isCurrent(attachmentSession: sessionB, leaveSession: sessionB), "reconnect ke percakapan lain")
        #expect(!sheet.isCurrent(attachmentSession: nil, leaveSession: sessionA), "agen tidak melayani lagi")
    }

    @Test
    func aConfirmationFollowsTheSessionWithTheBar() {
        let sheet = ChatSheet.leaveAgent(sessionA)
        #expect(sheet.isCurrent(attachmentSession: nil, leaveSession: sessionA), "masih antre setelah sapaan")
        #expect(!sheet.isCurrent(attachmentSession: sessionB, leaveSession: sessionB))
        #expect(!sheet.isCurrent(attachmentSession: nil, leaveSession: nil), "bar hilang")
    }

    @Test
    func conversationChangeClosesReferenceLetterSheets() {
        #expect(ChatSheet.referenceLetterPIN(messageID: "letter").afterConversationChange() == nil)
        let choices = ChatSheet.referenceLetterChoices(messageID: "letter", field: .format)
        #expect(choices.afterConversationChange() == nil)
        let leave = ChatSheet.leaveAgent(sessionA)
        #expect(leave.afterConversationChange() == leave)
    }

    /// Kartu reksa dana dibuang saat percakapan berganti, jadi sheet pilihan, S&K, konfirmasi, dan PIN ikut ditutup;
    /// sesi agen tidak berpengaruh.
    @Test(arguments: [
        ChatSheet.mutualFundChoices(messageID: "fund", field: .currency),
        ChatSheet.mutualFundTerms(messageID: "fund"),
        ChatSheet.mutualFundConfirmation(messageID: "fund"),
        ChatSheet.mutualFundPIN(messageID: "fund")
    ])
    func mutualFundSheetFollowsTheConversationOnly(sheet: ChatSheet) {
        #expect(sheet.mutualFundMessageID == "fund")
        #expect(sheet.isCurrent(attachmentSession: nil, leaveSession: nil))
        #expect(sheet.afterConversationChange() == nil)
        #expect(sheet.afterIntentCompletion(in: []) == sheet)
    }

    /// Gerbang sheet dari kartu, juga untuk PIN setelah konfirmasi: halaman nonaktif, sesi tidak siap (mis. 401 saat
    /// validasi berjalan), atau pesan yang sudah selesai tidak membuka sheet.
    @Test
    func cardSheetOpensOnlyOnAReadyPageForAPendingMessage() {
        let pin = ChatSheet.mutualFundPIN(messageID: "fund")
        let fund = ChatMessage(id: "fund", seq: 1, author: .assistant, text: "Reksa dana", status: .active)

        #expect(pin.opened(isEnabled: true, isReady: true, messages: [fund]) == pin)
        #expect(pin.opened(isEnabled: true, isReady: false, messages: [fund]) == nil)
        #expect(pin.opened(isEnabled: false, isReady: true, messages: [fund]) == nil)
        #expect(pin.opened(isEnabled: true, isReady: true, messages: [fund.receipted(successID: "fund-1")]) == nil)
    }

    /// `success-id` pada pesan pemilik menutup sheet reksa dana; pesan lain tidak.
    @Test
    func mutualFundSheetClosesWhenItsMessageIsCompleted() {
        let sheet = ChatSheet.mutualFundPIN(messageID: "fund")
        let fund = ChatMessage(id: "fund", seq: 1, author: .assistant, text: "Reksa dana", status: .active)
        let other = ChatMessage(id: "other", seq: 2, author: .assistant, text: "Lain", status: .active)

        #expect(sheet.afterIntentCompletion(in: [fund]) == sheet)
        #expect(sheet.afterIntentCompletion(in: [other.receipted(successID: "x")]) == sheet)
        #expect(sheet.afterIntentCompletion(in: [fund.receipted(successID: "fund-1")]) == nil)
    }
}
