//
//  IntentStepCard.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import DesignKit
import SwiftUI

/// Wadah bersama untuk intent berbentuk satu kartu dengan beberapa langkah (mis. pembelian reksa dana). Selama host
/// memvalidasi tampil titik loading seperti jawaban bot; validasi gagal = tidak ada kartu; setelah siap tampil
/// `StepCard` DesignKit dengan judul, subjudul, penanda langkah (VoiceOver: "Langkah n dari total · nama"), lalu isi
/// langkah dari pemakai. Intent baru cukup menyediakan judul, subjudul, fase, langkah (`IntentStep`), identifier, dan
/// isi tiap langkah.
@MainActor
struct IntentStepCard<Step: IntentStep, Content: View>: View {
    @Environment(\.locale) private var locale
    private let title: ChatCopy
    private let subtitle: ChatCopy
    private let stage: IntentCardStage
    private let step: Step
    private let identifiers: IntentStepCardIdentifiers
    private let content: Content

    init(
        title: ChatCopy,
        subtitle: ChatCopy,
        stage: IntentCardStage,
        step: Step,
        identifiers: IntentStepCardIdentifiers,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.subtitle = subtitle
        self.stage = stage
        self.step = step
        self.identifiers = identifiers
        self.content = content()
    }

    var body: some View {
        switch stage {
        case .validating:
            loading
        case .hidden:
            EmptyView()
        case .ready:
            card
        }
    }

    /// Titik yang sama dengan loading jawaban bot, karena kartu adalah lanjutan jawaban itu.
    private var loading: some View {
        TypingDots()
            .frame(maxWidth: .infinity, alignment: .leading)
            .accessibilityElement()
            .accessibilityLabel(String(ChatCopy.answerLoading, locale: locale))
            .accessibilityIdentifier(identifiers.loading)
    }

    private var card: some View {
        StepCard(
            title: String(title, locale: locale),
            subtitle: String(subtitle, locale: locale),
            current: step.number,
            total: Step.total,
            stepDescription: String(
                format: String(ChatCopy.intentStep, locale: locale),
                locale: locale,
                step.number,
                Step.total,
                String(step.title, locale: locale)
            )
        ) {
            content
        }
        .accessibilityIdentifier(identifiers.card)
    }
}
