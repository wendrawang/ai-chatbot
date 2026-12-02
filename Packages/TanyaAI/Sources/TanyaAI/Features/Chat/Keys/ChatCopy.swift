//
//  ChatCopy.swift
//  TanyaAI
//
//  Created by Wendra on 27/10/26.
//

/// Key copy Tanya AI di `Resources/*.lproj/Localizable.strings`. Satu-satunya tempat key ditulis;
/// `LocalizationTests` memastikan setiap case ada di en/id/zh-Hans dan tidak ada key yang yatim.
enum ChatCopy: String, CaseIterable {
    case placeholder = "chat.placeholder"
    case send = "chat.send"
    case title = "chat.title"
    case back = "chat.back"
    case stop = "chat.stop"
    case sendFailed = "chat.sendFailed"
    /// Label aksesibilitas tombol panah ke pesan terbaru.
    case scrollToLatest = "chat.scrollToLatest"
    /// Label VoiceOver titik berdenyut di bawah pertanyaan selama bot menyiapkan jawaban; tidak tampil di layar.
    /// TODO: Copy sementara dari tim iOS; ganti dengan copy final UI/UX.
    case answerLoading = "chat.answerLoading"
    /// Penanda langkah kartu bertahap intent (`IntentStepCard`) untuk VoiceOver: "Langkah n dari total · nama".
    /// TODO: Copy sementara dari tim iOS; ganti dengan copy final UI/UX.
    case intentStep = "intent.step"
    case shortcutsTitle = "welcome.shortcutsTitle"
    /// Bagian yang bisa diketuk ditulis sebagai link Markdown; tujuannya diabaikan.
    case welcomeTerms = "welcome.terms"
    /// Label pengirim di atas bubble agen; statis, bukan nama agen dari gateway.
    case liveAgentSender = "liveAgent.sender"
    case liveAgentTyping = "liveAgent.typing"
    case leaveAgentQueue = "liveAgent.leaveQueue"
    /// Bar di bawah header selama dilayani agen (Figma). TODO: Copy final id/zh dari UI/UX; sementara copy Figma.
    case agentSessionBanner = "liveAgent.session.banner"
    case endAgentSession = "liveAgent.session.end"
    /// Bottom sheet konfirmasi setelah End Session diketuk (Figma). TODO: Copy final id/zh dari UI/UX; sementara copy
    /// Figma seperti bar sesi agen.
    case leaveAgentConfirmTitle = "liveAgent.leaveConfirm.title"
    case leaveAgentConfirmMessage = "liveAgent.leaveConfirm.message"
    case leaveAgentConfirm = "liveAgent.leaveConfirm.confirm"
    case leaveAgentCancel = "liveAgent.leaveConfirm.cancel"
    /// Label aksesibilitas tombol lampiran saat dilayani agen.
    case liveAgentAttachment = "liveAgent.attachment"
    case agentConnectingTitle = "liveAgent.connecting.title"
    case agentConnectingMessage = "liveAgent.connecting.message"
    case agentConnectedTitle = "liveAgent.connected.title"
    case agentConnectedMessage = "liveAgent.connected.message"
    case agentEndedTitle = "liveAgent.ended.title"
    case agentEndedMessage = "liveAgent.ended.message"
    case agentCanceledTitle = "liveAgent.canceled.title"
    case agentCanceledMessage = "liveAgent.canceled.message"
    case agentUnavailableTitle = "liveAgent.unavailable.title"
    case agentUnavailableMessage = "liveAgent.unavailable.message"
    /// TODO: Copy sementara dari tim iOS; ganti dengan copy final UI/UX.
    case agentNotContinuedTitle = "liveAgent.notContinued.title"
    case agentNotContinuedMessage = "liveAgent.notContinued.message"
    /// Bottom sheet sumber lampiran setelah tombol `+` diketuk; judulnya `liveAgentAttachment`.
    case attachmentGallery = "attachment.gallery"
    case attachmentGalleryFormats = "attachment.gallery.formats"
    case attachmentFile = "attachment.file"
    case attachmentFileFormats = "attachment.file.formats"
    /// Label aksesibilitas grabber bottom sheet halaman chat (lampiran dan konfirmasi End Session).
    case sheetClose = "sheet.close"
    /// Snackbar lampiran yang ditolak. TODO: Copy sementara dari tim iOS; ganti dengan copy final UI/UX.
    case attachmentUnsupportedFormat = "attachment.unsupportedFormat"
    case attachmentTooLarge = "attachment.tooLarge"

    /// TODO: Copy sementara dari tim iOS; ganti dengan copy final UI/UX. Berlaku untuk semua key referenceLetter.
    case referenceLetterTitle = "referenceLetter.title"
    case referenceLetterConfirm = "referenceLetter.confirm"
    case referenceLetterCancel = "referenceLetter.cancel"
    case referenceLetterChoose = "referenceLetter.choose"
    case referenceLetterRequired = "referenceLetter.required"
    case referenceLetterPurpose = "referenceLetter.purpose"
    case referenceLetterFormat = "referenceLetter.format"
    case referenceLetterEmbassy = "referenceLetter.embassy"
    case referenceLetterAccounts = "referenceLetter.accounts"
    case referenceLetterCurrency = "referenceLetter.currency"
    case referenceLetterBalance = "referenceLetter.balance"
    case referenceLetterInvestment = "referenceLetter.investment"
    case referenceLetterLanguage = "referenceLetter.language"
    case referenceLetterEmail = "referenceLetter.email"
    case referenceLetterAddress = "referenceLetter.address"
    case referenceLetterAccountCount = "referenceLetter.accountCount"
    case referenceLetterPIN = "referenceLetter.PIN"
    case referenceLetterDeleteDigit = "referenceLetter.deleteDigit"
    case referenceLetterSubmitFailed = "referenceLetter.submitFailed"
    case referenceLetterComplete = "referenceLetter.complete"
    case referenceLetterCancelled = "referenceLetter.cancelled"
    case referenceLetterHistory = "referenceLetter.history"
    /// TODO: Copy sementara dari tim iOS; ganti dengan copy final UI/UX. Berlaku untuk semua key mutualFund.
    case mutualFundTitle = "mutualFund.title"
    case mutualFundSubtitle = "mutualFund.subtitle"
    case mutualFundChooseCategory = "mutualFund.chooseCategory"
    case mutualFundChooseProduct = "mutualFund.chooseProduct"
    case mutualFundShowMore = "mutualFund.showMore"
    case mutualFundStepChoose = "mutualFund.step.choose"
    case mutualFundStepDetail = "mutualFund.step.detail"
    case mutualFundRetry = "mutualFund.retry"
    case mutualFundCategory = "mutualFund.category"
    case mutualFundMoneyMarket = "mutualFund.category.moneyMarket"
    case mutualFundFixedIncome = "mutualFund.category.fixedIncome"
    case mutualFundBalanced = "mutualFund.category.balanced"
    case mutualFundEquity = "mutualFund.category.equity"
    case mutualFundCurrency = "mutualFund.filter.currency"
    case mutualFundCurrencyAll = "mutualFund.currency.all"
    case mutualFundEmpty = "mutualFund.empty"
    case mutualFundProductsFailed = "mutualFund.products.failed"
    case mutualFundDetailFailed = "mutualFund.detail.failed"
    case mutualFundProductRisk = "mutualFund.productRisk"
    case mutualFundAssets = "mutualFund.assets"
    case mutualFundHistory = "mutualFund.history"
    case mutualFundStepPurchase = "mutualFund.step.purchase"
    case mutualFundRiskWarning = "mutualFund.riskWarning"
    case mutualFundEmptyTitle = "mutualFund.empty.title"
    case mutualFundShowLess = "mutualFund.showLess"
    case mutualFundCancel = "mutualFund.cancel"
    case mutualFundConfirm = "mutualFund.confirm"
    case mutualFundProductInfo = "mutualFund.productInfo"
    case mutualFundMinimumPurchase = "mutualFund.minimumPurchase"
    case mutualFundMinimumRedemption = "mutualFund.minimumRedemption"
    case mutualFundAllocation = "mutualFund.allocation"
    case mutualFundCategoryName = "mutualFund.categoryName"
    case mutualFundRiskSuitable = "mutualFund.riskSuitable"
    case mutualFundRiskUnsuitable = "mutualFund.riskUnsuitable"
    case mutualFundAccount = "mutualFund.account"
    case mutualFundAccountsFailed = "mutualFund.accounts.failed"
    case mutualFundAmount = "mutualFund.amount"
    case mutualFundAmountPlaceholder = "mutualFund.amount.placeholder"
    case mutualFundTermsNotice = "mutualFund.terms.notice"
    case mutualFundTerms = "mutualFund.terms"
    case mutualFundTermsAgree = "mutualFund.terms.agree"
    case mutualFundTermsFailed = "mutualFund.terms.failed"
    case mutualFundFeeIncluded = "mutualFund.feeIncluded"
    case mutualFundPIN = "mutualFund.PIN"
    case mutualFundPinFailed = "mutualFund.pin.failed"
    case mutualFundDeleteDigit = "mutualFund.deleteDigit"
    case mutualFundPurchasedTitle = "mutualFund.purchased.title"
    case mutualFundPurchasedMessage = "mutualFund.purchased.message"
    case mutualFundPurchasedHistory = "mutualFund.purchased.history"
    case mutualFundReceipt = "mutualFund.receipt"
    case mutualFundCancelled = "mutualFund.cancelled"
}
