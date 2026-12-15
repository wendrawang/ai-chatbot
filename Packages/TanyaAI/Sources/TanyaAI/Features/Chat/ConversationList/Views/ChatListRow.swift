//
//  ChatListRow.swift
//  TanyaAI
//
//  Created by Wendra on 5/11/26.
//

import DesignKit
import SwiftUI

/// Isi satu baris table percakapan. Margin horizontal dan jarak antarbaris milik baris ini.
@MainActor
struct ChatListRow<Content: View>: View {
    @Environment(\.locale) private var locale
    let item: ChatListItem
    let welcome: WelcomeContent?
    let content: Content
    let actions: ChatRowActions
    var intents = ChatIntentCards()
    var onSheet: (ChatSheet) -> Void = { _ in }

    var body: some View {
        rowContent
            .frame(maxWidth: .infinity)
            .padding(.horizontal, FigmaSize.spacingLarge.scaledToArtwork)
            .padding(.top, item.topSpacing)
    }

    @ViewBuilder
    private var rowContent: some View {
        switch item {
        case .welcome(let isEnabled):
            welcomeSection(isEnabled: isEnabled)
        case .date(let day, _):
            dateChip(day)
        case .message(let row, _):
            VStack(alignment: .leading, spacing: FigmaSize.spacingLarge.scaledToArtwork) {
                MessageRow(row: row, actions: actions)
                if intents.isReferenceLetterEnabled, case .message(let message) = row {
                    referenceLetterCard(for: message)
                }
                if intents.isMutualFundEnabled, case .message(let message) = row {
                    mutualFundCard(for: message)
                }
            }
        case .followUps(let questions, let isEnabled):
            FollowUpsSection(questions: questions, isEnabled: isEnabled, onSelect: actions.onSelectFollowUp)
        case .liveAgentNotice(let notice, let isLeaveEnabled):
            LiveAgentNoticeCard(kind: notice.kind, isLeaveEnabled: isLeaveEnabled, onLeave: actions.onLeaveAgentQueue)
        case .agentTyping:
            agentTyping
        case .answerLoading:
            answerLoading
        case .content:
            VStack(spacing: .zero) { content }
        }
    }
}

// MARK: - Status

private extension ChatListRow {
    /// Titik memantul tanpa teks selama bot menyiapkan jawaban, supaya layar tidak terkesan diam; copy hanya untuk
    /// VoiceOver.
    var answerLoading: some View {
        TypingDots()
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement()
            .accessibilityLabel(String(ChatCopy.answerLoading, locale: locale))
            .accessibilityIdentifier(ChatElementIdentifier.answerLoading)
    }

    /// Titik kecil berwarna di kiri teks status (Regular 12) selama agen mengetik; dibacakan sebagai satu elemen.
    var agentTyping: some View {
        HStack(spacing: FigmaSize.spacingMedium.scaledToArtwork) {
            TypingDots(style: .inline)
            StatusCaption(text: String(ChatCopy.liveAgentTyping, locale: locale))
        }
        .accessibilityElement(children: .combine)
        .accessibilityIdentifier(ChatElementIdentifier.agentTyping)
    }
}

// MARK: - Helpers

private extension ChatListRow {
    @ViewBuilder
    func referenceLetterCard(for message: ChatMessage) -> some View {
        if let referenceLetter = intents.referenceLetter, message.successID == nil || referenceLetter.receipt != nil {
            if referenceLetter.layout != .hidden {
                ReferenceLetterCard(
                    form: referenceLetter,
                    messageID: message.id,
                    onSheet: onSheet,
                    onOpenLink: actions.onOpenLink
                )
            }
        } else {
            ReferenceLetterCard.status(
                copy: message.successID == nil ? .referenceLetterHistory : .referenceLetterComplete,
                locale: locale
            )
        }
    }

    /// Pesan dari history (tanpa flow) tampil sebagai kartu riwayat: berhasil (dengan bukti transaksi) bila pesan punya
    /// `success-id`, selain itu "pernah membuka". Form tidak dibuka lagi.
    @ViewBuilder
    func mutualFundCard(for message: ChatMessage) -> some View {
        if let flow = intents.mutualFund, message.successID == nil || flow.state.outcome != nil {
            MutualFundCard(
                flow: flow,
                onSheet: { onSheet(mutualFundSheet($0, messageID: message.id)) },
                onPreview: actions.onPreviewFile
            )
            .disabled(!intents.isEnabled)
        } else if let successID = message.successID {
            MutualFundStatusCard(kind: .purchasedInHistory) {
                guard intents.isEnabled else { return }
                intents.openMutualFundReceipt(successID)
            }
        } else {
            MutualFundStatusCard(kind: .opened)
        }
    }

    @ViewBuilder
    func welcomeSection(isEnabled: Bool) -> some View {
        if let welcome {
            WelcomeSection(
                content: welcome, isEnabled: isEnabled, onSelect: actions.onSelectShortcut,
                onOpenLink: actions.onOpenLink
            )
        }
    }

    @ViewBuilder
    func dateChip(_ day: ChatDayIdentifier) -> some View {
        if let date = day.date {
            TextChip(text: ChatDateFormat.dayLabel(for: date, locale: locale))
                .accessibilityIdentifier(ChatElementIdentifier.dateChip)
        }
    }

    func mutualFundSheet(_ request: MutualFundSheetRequest, messageID: String) -> ChatSheet {
        switch request {
        case .choices(let field):
            return .mutualFundChoices(messageID: messageID, field: field)
        case .terms:
            return .mutualFundTerms(messageID: messageID)
        case .confirmation:
            return .mutualFundConfirmation(messageID: messageID)
        case .pin:
            return .mutualFundPIN(messageID: messageID)
        }
    }
}
