//
//  MutualFundReviewSection.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import DesignKit
import SwiftUI

/// Langkah informasi produk (sketch 2 Des 2026): nama produk, "Informasi Produk" (profil risiko, dana kelolaan,
/// minimum pembelian dan penjualan), alokasi aset, dokumen yang diunduh host lalu dibuka di QuickLook halaman
/// (`onPreview`), lalu "Batalkan" (kembali ke daftar) dan "Konfirmasi" (lanjut ke pembelian) berdampingan.
@MainActor
struct MutualFundReviewSection: View {
    @Environment(\.locale) private var locale
    @Environment(\.designColors) private var colors
    let review: MutualFundReview
    let flow: MutualFundFlow
    /// Dari `flow` yang diamati kartu, supaya bagian ini digambar ulang saat unduhan mulai atau selesai.
    let downloadingDocumentID: String?
    let onPreview: (URL) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: FigmaSize.spacingLarge.scaledToArtwork) {
            Text(review.product.name)
                .designFont(.bodyStrong)
                .foregroundColor(colors.colorsTextPrimaryDark)
                .fixedSize(horizontal: false, vertical: true)
            detailContent
            IntentStepActions(
                isConfirmEnabled: review.detail.value != nil,
                onCancel: flow.backToCatalog,
                onConfirm: flow.confirmProduct
            )
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(ChatElementIdentifier.mutualFundDetail)
    }

    @ViewBuilder
    private var detailContent: some View {
        switch review.detail {
        case .loading:
            IntentCardLoading()
        case .loaded(let detail):
            information(detail)
            if !detail.allocations.isEmpty {
                ProportionBar(
                    title: String(ChatCopy.mutualFundAllocation, locale: locale),
                    segments: MutualFundAllocationColors.segments(detail.allocations, colors: colors, locale: locale)
                )
            }
            MutualFundDocumentList(documents: detail.documents, downloadingID: downloadingDocumentID, onOpen: open)
        case .failed:
            IntentLoadFailure(message: .mutualFundDetailFailed, onRetry: flow.retryDetail)
        }
    }

    private func information(_ detail: MutualFundDetail) -> some View {
        let currency = review.product.currency
        return VStack(alignment: .leading, spacing: FigmaSize.spacingMedium.scaledToArtwork) {
            Text(String(ChatCopy.mutualFundProductInfo, locale: locale))
                .designFont(.bodyStrong)
                .foregroundColor(colors.colorsTextPrimaryDark)
                .accessibilityAddTraits(.isHeader)
            KeyValueRow(label: String(ChatCopy.mutualFundProductRisk, locale: locale), value: detail.riskLevel)
            KeyValueRow(label: String(ChatCopy.mutualFundAssets, locale: locale), value: detail.managedAssets)
            KeyValueRow(
                label: String(ChatCopy.mutualFundMinimumPurchase, locale: locale),
                value: MutualFundFormat.price(detail.minimumPurchase, currency: currency, locale: locale)
            )
            KeyValueRow(
                label: String(ChatCopy.mutualFundMinimumRedemption, locale: locale),
                value: MutualFundFormat.price(detail.minimumRedemption, currency: currency, locale: locale)
            )
        }
    }
}

// MARK: - Actions

private extension MutualFundReviewSection {
    /// Host mengunduh dulu; berhasil = salinan lokal dibuka di QuickLook.
    func open(_ document: MutualFundDocument) {
        Task {
            guard let file = await flow.openDocument(document) else { return }
            onPreview(file)
        }
    }
}
