//
//  TanyaAIBridge+Sheets.swift
//  TanyaAI
//
//  Created by Wendra on 10/12/26.
//

extension TanyaAIBridge {
    /// `ChatSheet.opened` dengan kesiapan dan pesan bridge saat ini; nil = sheet dari kartu tidak dibuka.
    func openableSheet(_ candidate: ChatSheet, isEnabled: Bool) -> ChatSheet? {
        candidate.opened(isEnabled: isEnabled, isReady: isReady, messages: messages)
    }
}
