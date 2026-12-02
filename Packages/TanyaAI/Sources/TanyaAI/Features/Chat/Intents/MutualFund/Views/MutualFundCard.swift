//
//  MutualFundCard.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import DesignKit
import SwiftUI

/// Form pembelian reksa dana di bawah pesan bot, memakai wadah bersama `IntentStepCard`: isinya berganti per langkah.
/// Tinggi kartu mengikuti isi langkah; table mengukur ulang baris setiap `flow.state` berubah.
@MainActor
struct MutualFundCard: View {
    @ObservedObject var flow: MutualFundFlow
    /// Membuka bottom sheet jenis reksa dana atau mata uang milik kartu ini.
    let onChoose: (MutualFundChoiceField) -> Void

    var body: some View {
        IntentStepCard(
            title: .mutualFundTitle,
            stage: flow.state.stage,
            step: flow.state.step,
            identifiers: IntentStepCardIdentifiers(
                loading: ChatElementIdentifier.mutualFundLoading,
                card: ChatElementIdentifier.mutualFundCard
            )
        ) {
            content
        }
    }

    @ViewBuilder
    private var content: some View {
        if let review = flow.state.review {
            MutualFundReviewSection(review: review, flow: flow)
        } else {
            MutualFundCatalogSection(
                riskProfile: flow.state.riskProfile,
                catalog: flow.state.catalog,
                flow: flow,
                onChoose: onChoose
            )
        }
    }

    /// Kartu pengganti untuk pesan dari history: form tidak dibuka lagi.
    static func history(locale: Locale) -> some View {
        NoticeCard(
            title: String(ChatCopy.mutualFundTitle, locale: locale),
            message: String(ChatCopy.mutualFundHistory, locale: locale)
        ) {
            Image(DesignIcon.checkmark).resizable().scaledToFit()
        }
        .accessibilityIdentifier(ChatElementIdentifier.mutualFundHistory)
    }
}
