//
//  MutualFundCard.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import DesignKit
import SwiftUI

/// Form pembelian reksa dana di bawah pesan bot: satu kartu yang isinya berganti per langkah, dengan progres di atas.
/// Tinggi kartu mengikuti isi langkah; table mengukur ulang baris setiap `flow.state` berubah.
@MainActor
struct MutualFundCard: View {
    @Environment(\.locale) private var locale
    @ObservedObject var flow: MutualFundFlow
    /// Membuka bottom sheet jenis reksa dana atau mata uang milik kartu ini.
    let onChoose: (MutualFundChoiceField) -> Void

    var body: some View {
        switch flow.state.stage {
        case .validating:
            loading
        case .hidden:
            EmptyView()
        case .ready:
            surface
        }
    }

    /// Titik yang sama dengan loading jawaban bot, karena kartu adalah lanjutan jawaban itu.
    private var loading: some View {
        TypingDots()
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement()
            .accessibilityLabel(String(ChatCopy.answerLoading, locale: locale))
            .accessibilityIdentifier(ChatElementIdentifier.mutualFundLoading)
    }

    private var surface: some View {
        VStack(alignment: .leading, spacing: FigmaSize.spacingLarge.scaledToArtwork) {
            progress
            content
        }
        .padding(FigmaSize.spacingLarge.scaledToArtwork)
        .frame(maxWidth: .infinity, alignment: .leading)
        .cardStyle(isOutlined: false)
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(ChatElementIdentifier.mutualFundCard)
    }

    private var progress: some View {
        let step = flow.state.step
        return StepProgress(
            title: String(ChatCopy.mutualFundTitle, locale: locale),
            step: String(
                format: String(ChatCopy.mutualFundStep, locale: locale),
                locale: locale,
                step.rawValue,
                String(step.title, locale: locale)
            ),
            counter: String(
                format: String(ChatCopy.mutualFundStepCounter, locale: locale),
                locale: locale,
                step.rawValue,
                MutualFundStep.total
            ),
            current: step.rawValue,
            total: MutualFundStep.total
        )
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
