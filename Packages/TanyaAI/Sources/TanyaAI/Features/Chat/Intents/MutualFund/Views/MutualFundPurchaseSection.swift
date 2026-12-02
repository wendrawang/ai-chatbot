//
//  MutualFundPurchaseSection.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import DesignKit
import SwiftUI

/// Langkah pembelian (sketch 2 Des 2026): kepala produk, sumber dana (rekening bawaan dari host; daftar di bottom
/// sheet), nominal, pemberitahuan, syarat & ketentuan (bottom sheet HTML, centang hijau setelah disetujui), baris biaya
/// yang selalu tampil, lalu "Batalkan" (kembali ke informasi produk) dan "Konfirmasi" (pemeriksaan host lalu PIN).
@MainActor
struct MutualFundPurchaseSection: View {
    @Environment(\.locale) private var locale
    @Environment(\.designColors) private var colors
    /// Teks field apa adanya; diformat ulang setiap berubah, yang disimpan flow hanya angkanya.
    @State private var amountInput = String()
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
            }
            .disabled(purchase.isPreparing)
            // Selalu tampil dan selalu aktif (keputusan user 2 Des 2026); hanya informasi.
            ToggleRow(label: String(ChatCopy.mutualFundFeeIncluded, locale: locale), isOn: .constant(true))
            MutualFundStepActions(
                isConfirmEnabled: flow.isPurchaseConfirmable,
                isLoading: purchase.isPreparing,
                onCancel: flow.backToReview,
                onConfirm: confirm
            )
        }
    }

    private var amountField: some View {
        TextInputField(
            label: String(ChatCopy.mutualFundAmount, locale: locale),
            text: $amountInput,
            placeholder: String(ChatCopy.mutualFundAmountPlaceholder, locale: locale),
            keyboard: .numberPad
        )
        .accessibilityIdentifier(ChatElementIdentifier.mutualFundAmount)
        .onAppear { amountInput = formattedAmount(flow.amountDigits) }
        .onChange(of: amountInput, perform: reformatAmount)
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
                Text(String(ChatCopy.mutualFundTerms, locale: locale))
                    .designFont(.body)
                    .foregroundColor(colors.colorsTextPrimaryDark)
                    .frame(maxWidth: .infinity, alignment: .leading)
                termsMark
            }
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

    func formattedAmount(_ digits: String) -> String {
        MutualFundFormat.amount(digits, currency: purchase.product.currency, locale: locale)
    }
}

// MARK: - Actions

private extension MutualFundPurchaseSection {
    /// Field menampilkan "IDR 88.000.000"; yang disimpan hanya angkanya. Teks ditulis balik di sini karena binding
    /// terhitung tidak memperbarui `TextField` yang sedang diedit.
    func reformatAmount(_ text: String) {
        guard let digits = MutualFundFormat.amountDigits(from: text, locale: locale) else {
            // Pecahan bukan nol ditolak; field kembali ke nominal terakhir.
            amountInput = formattedAmount(flow.amountDigits)
            return
        }
        flow.amountDigits = digits
        let formatted = formattedAmount(digits)
        guard formatted != text else { return }
        amountInput = formatted
    }

    /// Pemeriksaan host dulu; sheet PIN dibuka hanya setelah sukses.
    func confirm() {
        Task {
            guard await flow.prepare() else { return }
            onSheet(.pin)
        }
    }
}
