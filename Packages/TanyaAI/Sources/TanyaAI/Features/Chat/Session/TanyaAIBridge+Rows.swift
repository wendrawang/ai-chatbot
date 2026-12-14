//
//  TanyaAIBridge+Rows.swift
//  TanyaAI
//
//  Created by Wendra on 22/11/26.
//

import Foundation

extension TanyaAIBridge {
    /// Isi table halaman chat dari state bridge; `rowInputs` dan `latestJumpID` milik halaman.
    func tableState(
        rowInputs: ChatRowInputs,
        latestJumpID: UUID?,
        isEnabled: Bool,
        isWelcomeAvailable: Bool,
        isContentInjected: Bool
    ) -> ChatTableState {
        ChatTableState(
            items: listItems(
                isEnabled: isEnabled,
                isWelcomeAvailable: isWelcomeAvailable,
                isContentInjected: isContentInjected
            ),
            sentQuestionID: latestSentQuestionID,
            incomingMessageID: incomingContentID(latestNotice: visibleLiveAgentNotices.last),
            latestJumpID: latestJumpID,
            historyPhase: historyPhase,
            rowInputs: rowInputs,
            referenceLetterLayouts: referenceLetterLayouts,
            mutualFundStates: mutualFundStates
        )
    }

    func listItems(
        isEnabled: Bool,
        isWelcomeAvailable: Bool,
        isContentInjected: Bool
    ) -> [ChatListItem] {
        var items = [ChatListItem](rows: rows(isRetryEnabled: isEnabled))
            .inserting(visibleLiveAgentNotices, isLeaveEnabled: isEnabled && !isLeavingAgent)
            .appendingAnswerLoading(isAwaitingReply: isAwaitingReply)
        if isWelcomeAvailable, isWelcomeVisible {
            items.insert(.welcome(isEnabled: isEnabled && isReady && !isAwaitingReply), at: .zero)
        }
        if isAgentTyping {
            items.append(.agentTyping)
        }
        if !followUps.isEmpty {
            items.append(.followUps(followUps, isEnabled: isEnabled && isReady && !isAwaitingReply))
        }
        if isContentInjected {
            items.append(.content)
        }
        return items
    }

    /// Kartu intent untuk satu baris; `isEnabled` dari host.
    func intentCards(for item: ChatListItem, isEnabled: Bool) -> ChatIntentCards {
        ChatIntentCards(
            referenceLetter: referenceLetter(for: item),
            isReferenceLetterEnabled: isReferenceLetterEnabled(for: item),
            mutualFund: mutualFund(for: item),
            isMutualFundEnabled: isMutualFundEnabled(for: item),
            openMutualFundReceipt: { [weak self] in
                self?.hostServices?.mutualFund?.openTransactionReceipt(successID: $0)
            },
            isEnabled: isEnabled
        )
    }
}
