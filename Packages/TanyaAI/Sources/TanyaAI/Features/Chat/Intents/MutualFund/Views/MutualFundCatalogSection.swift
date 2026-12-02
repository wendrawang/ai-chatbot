//
//  MutualFundCatalogSection.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import DesignKit
import SwiftUI

/// Langkah pilih produk: profil risiko, jenis reksa dana dan mata uang (pilihannya di bottom sheet), "Urutkan dan
/// filter", lalu
/// produk (lima dulu, sisanya lewat "Lihat semua"). Profil risiko dan daftar dimuat terpisah; salah satu gagal tidak
/// menahan yang lain.
@MainActor
struct MutualFundCatalogSection: View {
    @Environment(\.locale) private var locale
    @Environment(\.designColors) private var colors
    let riskProfile: MutualFundLoad<MutualFundRiskProfile>
    let catalog: MutualFundCatalog
    let flow: MutualFundFlow
    /// Membuka bottom sheet jenis reksa dana atau mata uang.
    let onChoose: (MutualFundChoiceField) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: FigmaSize.spacingLarge.scaledToArtwork) {
            riskProfileBadge
            products
        }
    }

    @ViewBuilder
    private var riskProfileBadge: some View {
        switch riskProfile {
        case .loading:
            IntentCardLoading(alignment: .leading)
        case .loaded(let profile):
            ToneBadge(
                text: String(
                    format: String(ChatCopy.mutualFundRiskProfile, locale: locale),
                    locale: locale,
                    profile.name
                ),
                tone: .neutral
            )
            .accessibilityIdentifier(ChatElementIdentifier.mutualFundRiskProfile)
        case .failed:
            MutualFundFailure(message: .mutualFundRiskProfileFailed, onRetry: flow.retryRiskProfile)
        }
    }

    @ViewBuilder
    private var products: some View {
        switch catalog.products {
        case .loading:
            IntentCardLoading()
        case .loaded:
            let listing = catalog.listing
            VStack(alignment: .leading, spacing: FigmaSize.spacingMedium.scaledToArtwork) {
                choiceFields
                filterToggle(count: listing.matching.count)
                if catalog.isFilterOpen {
                    MutualFundFilterPanel(catalog: catalog, flow: flow)
                }
                productList(listing)
            }
        case .failed:
            MutualFundFailure(message: .mutualFundProductsFailed, onRetry: flow.retryProducts)
        }
    }

    /// Jenis dan mata uang berdampingan dengan lebar sama.
    private var choiceFields: some View {
        HStack(alignment: .top, spacing: FigmaSize.spacingMedium.scaledToArtwork) {
            SelectField(
                label: String(ChatCopy.mutualFundCategory, locale: locale),
                value: catalog.category.map { String($0.title, locale: locale) },
                placeholder: String(ChatCopy.mutualFundCategory, locale: locale),
                onTap: { onChoose(.category) }
            )
            .accessibilityIdentifier(ChatElementIdentifier.mutualFundCategory)
            SelectField(
                label: String(ChatCopy.mutualFundCurrency, locale: locale),
                value: catalog.filter.currency ?? String(ChatCopy.mutualFundCurrencyAll, locale: locale),
                placeholder: String(ChatCopy.mutualFundCurrency, locale: locale),
                onTap: { onChoose(.currency) }
            )
            .accessibilityIdentifier(ChatElementIdentifier.mutualFundCurrency)
        }
    }

    private func filterToggle(count: Int) -> some View {
        Button(action: flow.toggleFilterPanel) {
            HStack(spacing: FigmaSize.spacingSmall.scaledToArtwork) {
                Text(String(ChatCopy.mutualFundSortAndFilter, locale: locale))
                    .designFont(.bodyStrong)
                    .foregroundColor(colors.colorsTextPrimaryDark)
                Image(DesignIcon.chevronDown).resizable().scaledToFit()
                    .frame(width: iconSize, height: iconSize)
                    .rotationEffect(.radians(catalog.isFilterOpen ? .pi : .zero))
                    .foregroundColor(colors.colorsIconDark)
                    .accessibilityHidden(true)
                Spacer(minLength: FigmaSize.spacingMedium.scaledToArtwork)
                Text(productCount(count))
                    .designFont(.caption)
                    .foregroundColor(colors.colorsTextSecondary)
            }
            .padding(.vertical, FigmaSize.spacingMedium.scaledToArtwork)
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
        .accessibilityAddTraits(catalog.isFilterOpen ? .isSelected : [])
        .accessibilityIdentifier(ChatElementIdentifier.mutualFundFilterToggle)
    }

    @ViewBuilder
    private func productList(_ listing: MutualFundListing) -> some View {
        if listing.matching.isEmpty {
            StatusCaption(text: String(ChatCopy.mutualFundEmpty, locale: locale))
        }
        ForEach(listing.visible) { product in
            productCard(product)
        }
        if listing.isExpandable {
            FilledButton(title: seeAllTitle(listing.matching.count), variant: .outlined, onTap: flow.expandProducts)
                .accessibilityIdentifier(ChatElementIdentifier.mutualFundSeeAll)
        }
    }

    private func productCard(_ product: MutualFundProduct) -> some View {
        ValueCard(
            imageURL: product.logoURL,
            title: product.name,
            value: MutualFundFormat.price(product.netAssetValue, currency: product.currency, locale: locale),
            caption: product.riskLevel,
            onTap: { flow.choose(product) },
            badge: {
                ToneBadge(
                    text: String(
                        format: String(ChatCopy.mutualFundAnnualReturn, locale: locale),
                        locale: locale,
                        MutualFundFormat.signedPercent(product.annualReturn, locale: locale)
                    ),
                    tone: product.annualReturn < .zero ? .negative : .positive
                )
            }
        )
        .accessibilityIdentifier(ChatElementIdentifier.mutualFundProduct)
    }
}

// MARK: - Helpers

private extension MutualFundCatalogSection {
    var iconSize: CGFloat { FigmaSize.weightIconSmall.scaledToArtwork }

    func productCount(_ count: Int) -> String {
        String(format: String(ChatCopy.mutualFundProductCount, locale: locale), locale: locale, count)
    }

    func seeAllTitle(_ count: Int) -> String {
        String(format: String(ChatCopy.mutualFundSeeAll, locale: locale), locale: locale, count)
    }
}
