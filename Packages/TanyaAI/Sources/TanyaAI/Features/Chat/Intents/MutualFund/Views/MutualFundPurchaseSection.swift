//
//  MutualFundPurchaseSection.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import DesignKit
import SwiftUI

/// Langkah pembelian (sketch 2 Des 2026): kepala produk, sumber dana (rekening bawaan dari host; daftar di bottom
/// sheet), nominal, pemberitahuan, kartu syarat & ketentuan (bottom sheet HTML, centang hijau setelah disetujui),
/// toggle biaya (nyala sejak awal, bisa diubah, ikut dikirim), lalu "Batalkan" (kembali ke informasi produk) dan
/// "Konfirmasi" (pemeriksaan host lalu PIN).
@MainActor
struct MutualFundPurchaseSection: View {
    @Environment(\.locale) private var locale
    @Environment(\.designColors) private var colors
    let purchase: MutualFundPurchase
    @ObservedObject var flow: MutualFundFlow
    let onSheet: (MutualFundSheetRequest) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: FigmaSize.spacingLarge.scaledToArtwork) {
            MutualFundProductHeader(product: purchase.product)
            SeparatorLine()
            // Terkunci selama host memeriksa, supaya yang dikirim bersama PIN sama dengan yang diperiksa.
            Group {
                accountField
                amountField
                Text(String(ChatCopy.mutualFundTermsNotice, locale: locale))
                    .designFont(.caption)
                    .foregroundColor(colors.colorsTextSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                termsRow
                feeToggle
            }
            .disabled(purchase.isPreparing)
            IntentStepActions(
                isConfirmEnabled: flow.isPurchaseConfirmable,
                isLoading: purchase.isPreparing,
                onCancel: flow.backToReview,
                onConfirm: confirm
            )
        }
    }

    /// Pilihan nasabah ikut dikirim ke host bersama pembelian (keputusan user 9 Des 2026).
    private var feeToggle: some View {
        ToggleRow(
            label: String(ChatCopy.mutualFundFeeIncluded, locale: locale),
            isOn: Binding(get: { purchase.isFeeIncluded }, set: flow.setFeeIncluded)
        )
        .accessibilityIdentifier(ChatElementIdentifier.mutualFundFeeIncluded)
    }

    private var amountField: some View {
        AmountField(
            label: String(ChatCopy.mutualFundAmount, locale: locale),
            value: $flow.amount,
            currency: purchase.product.currency,
            placeholder: String(ChatCopy.mutualFundAmountPlaceholder, locale: locale)
        )
        .accessibilityIdentifier(ChatElementIdentifier.mutualFundAmount)
    }

    @ViewBuilder
    private var accountField: some View {
        switch purchase.account {
        case .loading:
            IntentCardLoading(alignment: .leading)
        case .loaded(let account):
            SelectField(
                label: String(ChatCopy.mutualFundAccount, locale: locale),
                value: account?.title,
                placeholder: String(ChatCopy.mutualFundAccount, locale: locale),
                onTap: { onSheet(.choices(.account)) }
            )
            .accessibilityIdentifier(ChatElementIdentifier.mutualFundAccount)
        case .failed:
            EmptyView()
        }
    }

    private var termsRow: some View {
        Button {
            onSheet(.terms)
        } label: {
            HStack(spacing: FigmaSize.spacingMedium.scaledToArtwork) {
                Text(String(ChatCopy.intentTerms, locale: locale))
                    .designFont(.body)
                    .foregroundColor(colors.colorsTextPrimaryDark)
                    .frame(maxWidth: .infinity, alignment: .leading)
                termsMark
            }
            .padding(FigmaSize.spacingLarge.scaledToArtwork)
            // Sketch 4 Des 2026: kartu tanpa garis tepi, hanya bayangan.
            .cardStyle(isOutlined: false)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(purchase.isTermsAccepted ? .isSelected : [])
        .accessibilityIdentifier(ChatElementIdentifier.mutualFundTerms)
    }

    @ViewBuilder
    private var termsMark: some View {
        if purchase.isTermsAccepted {
            Image(DesignIcon.checkmark).resizable().scaledToFit()
                .padding(FigmaSize.spacingSmall.scaledToArtwork)
                .foregroundColor(colors.colorsIconLight)
                .frame(width: iconSize, height: iconSize)
                .background(Circle().fill(colors.colorsIconSuccess))
                .accessibilityHidden(true)
        } else {
            Image(DesignIcon.chevronRight).resizable().scaledToFit()
                .frame(width: iconSize, height: iconSize)
                .foregroundColor(colors.colorsIconDark)
                .accessibilityHidden(true)
        }
    }
}

// MARK: - Helpers

private extension MutualFundPurchaseSection {
    var iconSize: CGFloat { FigmaSize.weightIconSmall.scaledToArtwork }
}

// MARK: - Actions

private extension MutualFundPurchaseSection {
    /// Pemeriksaan host dulu; sheet PIN dibuka hanya setelah sukses.
    func confirm() {
        Task {
            guard await flow.prepare() else { return }
            onSheet(.pin)
        }
    }
}
