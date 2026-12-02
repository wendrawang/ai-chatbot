//
//  MutualFundReviewSection.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import DesignKit
import SwiftUI

/// Langkah detail produk yang ringkas: kepala produk dari daftar, NAB terbaru, grafik per periode, tiga baris info,
/// dokumen, "Lihat detail lengkap" ke halaman host, lalu "Lanjut" dan "Ganti produk". Detail dan grafik dimuat
/// terpisah.
@MainActor
struct MutualFundReviewSection: View {
    @Environment(\.locale) private var locale
    @Environment(\.designColors) private var colors
    let review: MutualFundReview
    let flow: MutualFundFlow

    var body: some View {
        VStack(alignment: .leading, spacing: FigmaSize.spacingLarge.scaledToArtwork) {
            header
            detailContent
            MutualFundChartSection(review: review, flow: flow)
            if let detail = review.detail.value {
                information(detail)
            }
            actions
        }
        .accessibilityElement(children: .contain)
        .accessibilityIdentifier(ChatElementIdentifier.mutualFundDetail)
    }

    private var header: some View {
        HStack(spacing: FigmaSize.spacingMedium.scaledToArtwork) {
            RemoteImage(url: review.product.logoURL, pointSize: logoSize) {
                logoPlaceholder
            } fallback: {
                logoPlaceholder
            }
            .frame(width: logoSize, height: logoSize)
            .clipShape(Circle())
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: FigmaSize.spacingSmall.scaledToArtwork) {
                Text(review.product.name)
                    .designFont(.bodyStrong)
                    .foregroundColor(colors.colorsTextPrimaryDark)
                Text(String(review.product.category.title, locale: locale))
                    .designFont(.caption)
                    .foregroundColor(colors.colorsTextSecondary)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .accessibilityElement(children: .combine)
    }

    private var logoPlaceholder: some View {
        Circle().fill(colors.colorsSurfaceSelected)
    }

    @ViewBuilder
    private var detailContent: some View {
        switch review.detail {
        case .loading:
            IntentCardLoading()
        case .loaded(let detail):
            valuation(detail)
        case .failed:
            MutualFundFailure(message: .mutualFundDetailFailed, onRetry: flow.retryDetail)
        }
    }

    private func valuation(_ detail: MutualFundDetail) -> some View {
        VStack(alignment: .leading, spacing: FigmaSize.spacingSmall.scaledToArtwork) {
            Text(
                String(
                    format: String(ChatCopy.mutualFundValuation, locale: locale),
                    locale: locale,
                    ChatDateFormat.dayLabel(for: detail.valuationDate, locale: locale)
                )
            )
            .designFont(.caption)
            .foregroundColor(colors.colorsTextSecondary)
            Text(MutualFundFormat.price(detail.netAssetValue, currency: review.product.currency, locale: locale))
                .designFont(.title)
                .foregroundColor(colors.colorsTextPrimaryDark)
        }
        .accessibilityElement(children: .combine)
    }

    private func information(_ detail: MutualFundDetail) -> some View {
        VStack(alignment: .leading, spacing: FigmaSize.spacingMedium.scaledToArtwork) {
            KeyValueRow(label: String(ChatCopy.mutualFundProductRisk, locale: locale), value: detail.riskLevel)
            KeyValueRow(
                label: String(ChatCopy.mutualFundAssets, locale: locale),
                value: MutualFundFormat.compactPrice(
                    detail.managedAssets,
                    currency: review.product.currency,
                    locale: locale
                )
            )
            KeyValueRow(label: String(ChatCopy.mutualFundPurchaseType, locale: locale), value: detail.purchaseType)
            ForEach(detail.documents) { document in
                FilledButton(title: downloadTitle(document), variant: .outlined) {
                    flow.openDocument(document)
                }
            }
        }
    }

    private var actions: some View {
        VStack(alignment: .leading, spacing: FigmaSize.spacingMedium.scaledToArtwork) {
            FilledButton(
                title: String(ChatCopy.mutualFundFullDetail, locale: locale),
                variant: .outlined,
                onTap: flow.openProductDetail
            )
            FilledButton(title: String(ChatCopy.mutualFundContinue, locale: locale), onTap: flow.continuePurchase)
                .accessibilityIdentifier(ChatElementIdentifier.mutualFundContinue)
            if review.isComingSoonShown {
                StatusCaption(text: String(ChatCopy.mutualFundComingSoon, locale: locale))
                    .accessibilityIdentifier(ChatElementIdentifier.mutualFundComingSoon)
            }
            FilledButton(
                title: String(ChatCopy.mutualFundChangeProduct, locale: locale),
                variant: .outlined,
                onTap: flow.changeProduct
            )
            .accessibilityIdentifier(ChatElementIdentifier.mutualFundChangeProduct)
        }
    }
}

// MARK: - Helpers

private extension MutualFundReviewSection {
    var logoSize: CGFloat { CustomSizes.ValueCard.image.scaledToArtwork }

    func downloadTitle(_ document: MutualFundDocument) -> String {
        String(format: String(ChatCopy.mutualFundDownload, locale: locale), locale: locale, document.title)
    }
}
