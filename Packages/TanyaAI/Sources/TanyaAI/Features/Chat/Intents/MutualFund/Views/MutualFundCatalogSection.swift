//
//  MutualFundCatalogSection.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import DesignKit
import SwiftUI

/// Langkah pilih produk (Figma "Pembelian Reksadana"): "Pilih Kategori" dengan jenis reksa dana dan mata uang
/// berdampingan (pilihannya di bottom sheet), petunjuk, lalu baris produk lima dulu dan "Tampilkan lebih banyak".
@MainActor
struct MutualFundCatalogSection: View {
    @Environment(\.locale) private var locale
    @Environment(\.designColors) private var colors
    let catalog: MutualFundCatalog
    let flow: MutualFundFlow
    /// Membuka bottom sheet jenis reksa dana atau mata uang.
    let onChoose: (MutualFundChoiceField) -> Void

    var body: some View {
        switch catalog.products {
        case .loading:
            IntentCardLoading()
        case .loaded:
            let listing = catalog.listing
            VStack(alignment: .leading, spacing: FigmaSize.spacingLarge.scaledToArtwork) {
                choiceFields
                productList(listing)
            }
        case .failed:
            MutualFundFailure(message: .mutualFundProductsFailed, onRetry: flow.retryProducts)
        }
    }

    /// Satu label "Pilih Kategori" untuk jenis dan mata uang yang berdampingan dengan lebar sama.
    private var choiceFields: some View {
        VStack(alignment: .leading, spacing: FigmaSize.spacingMedium.scaledToArtwork) {
            Text(String(ChatCopy.mutualFundChooseCategory, locale: locale))
                .designFont(.body)
                .foregroundColor(colors.colorsTextSecondary)
            HStack(alignment: .top, spacing: FigmaSize.spacingMedium.scaledToArtwork) {
                SelectField(
                    value: catalog.category.map { String($0.title, locale: locale) },
                    placeholder: String(ChatCopy.mutualFundCategory, locale: locale),
                    onTap: { onChoose(.category) }
                )
                .accessibilityIdentifier(ChatElementIdentifier.mutualFundCategory)
                SelectField(
                    value: catalog.currency ?? String(ChatCopy.mutualFundCurrencyAll, locale: locale),
                    placeholder: String(ChatCopy.mutualFundCurrency, locale: locale),
                    onTap: { onChoose(.currency) }
                )
                .accessibilityIdentifier(ChatElementIdentifier.mutualFundCurrency)
            }
        }
    }

    @ViewBuilder
    private func productList(_ listing: MutualFundListing) -> some View {
        if listing.matching.isEmpty {
            StatusCaption(text: String(ChatCopy.mutualFundEmpty, locale: locale))
        } else {
            VStack(alignment: .leading, spacing: .zero) {
                Text(String(ChatCopy.mutualFundChooseProduct, locale: locale))
                    .designFont(.body)
                    .foregroundColor(colors.colorsTextSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                ForEach(listing.visible) { product in
                    productRow(product)
                }
            }
        }
        if listing.isExpandable {
            FilledButton(
                title: String(ChatCopy.mutualFundShowMore, locale: locale),
                variant: .outlined,
                onTap: flow.expandProducts
            )
            .accessibilityIdentifier(ChatElementIdentifier.mutualFundSeeAll)
        }
    }

    private func productRow(_ product: MutualFundProduct) -> some View {
        ValueRow(
            title: product.name,
            value: MutualFundFormat.price(product.netAssetValue, currency: product.currency, locale: locale),
            onTap: { flow.choose(product) },
            badge: {
                ToneBadge(
                    text: MutualFundFormat.metric(product.highlight, locale: locale),
                    tone: product.highlight.percent < .zero ? .negative : .positive
                )
            }
        )
        .accessibilityIdentifier(ChatElementIdentifier.mutualFundProduct)
    }
}
