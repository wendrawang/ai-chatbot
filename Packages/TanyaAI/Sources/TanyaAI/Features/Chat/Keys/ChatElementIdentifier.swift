//
//  ChatElementIdentifier.swift
//  TanyaAI
//
//  Created by Wendra on 17/10/26.
//

/// Technical identifiers are separate from localized user-facing strings.
enum ChatElementIdentifier {
    static let welcome = "chat.welcome"
    static let loading = "chat.loading"
    static let messages = "chat.messages"
    static let scrollToLatest = "chat.scrollToLatest"
    static let question = "chat.question"
    static let failedQuestion = "chat.question.failed"
    /// Kartu lampiran nasabah: terkirim, sedang dikirim, dan gagal.
    static let attachment = "chat.attachment"
    static let sendingAttachment = "chat.attachment.sending"
    static let failedAttachment = "chat.attachment.failed"
    static let dateChip = "chat.date"
    static let answer = "chat.answer"
    static let agentMessage = "chat.agent.message"
    static let agentTyping = "chat.agent.typing"
    static let answerLoading = "chat.answer.loading"
    static let liveAgentNotice = "chat.agent.notice"
    /// Tombol batal di dalam kartu antre.
    static let leaveAgentQueue = "chat.agent.leaveQueue"
    /// Bar sesi agen di bawah header; End Session di dalamnya dicari lewat label.
    static let agentSessionBanner = "chat.agent.session"

    /// Saran pertanyaan lanjutan ke-`index` (mulai 0) sesuai urutan dari gateway.
    static func followUp(_ index: Int) -> String { "chat.followUp.\(index)" }

    /// Kartu shortcut ke-`index` (mulai 0) sesuai urutan dari BE.
    static func shortcut(_ index: Int) -> String { "welcome.shortcut.\(index)" }

    static let referenceLetterLoading = "chat.referenceLetter.loading"
    static let referenceLetterForm = "chat.referenceLetter.form"
    static let referenceLetterCancelled = "chat.referenceLetter.cancelled"
    static let referenceLetterSuccess = "chat.referenceLetter.success"
    static let mutualFundLoading = "chat.mutualFund.loading"
    static let mutualFundCard = "chat.mutualFund.card"
    static let mutualFundCategory = "chat.mutualFund.category"
    static let mutualFundCurrency = "chat.mutualFund.currency"
    static let mutualFundProduct = "chat.mutualFund.product"
    static let mutualFundSeeAll = "chat.mutualFund.seeAll"
    static let mutualFundDetail = "chat.mutualFund.detail"
    static let mutualFundHistory = "chat.mutualFund.history"
    static let mutualFundRiskWarning = "chat.mutualFund.riskWarning"
    static let mutualFundEmpty = "chat.mutualFund.empty"
    static let intentCancel = "chat.intent.cancel"
    static let intentConfirm = "chat.intent.confirm"
    static let mutualFundAccount = "chat.mutualFund.account"
    static let mutualFundAmount = "chat.mutualFund.amount"
    static let mutualFundTerms = "chat.mutualFund.terms"
    static let mutualFundFeeIncluded = "chat.mutual.fund.fee.included"
    static let mutualFundPurchased = "chat.mutualFund.purchased"
    static let intentReceipt = "chat.intent.receipt"
    static let mutualFundCancelled = "chat.mutualFund.cancelled"
}
