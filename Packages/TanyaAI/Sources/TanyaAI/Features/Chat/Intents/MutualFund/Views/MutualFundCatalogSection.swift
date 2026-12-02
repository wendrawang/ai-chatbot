//
//  MutualFundCatalogSection.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import DesignKit
import SwiftUI

/// Langkah pilih produk: "Pilih Kategori" (jenis lebar, mata uang sempit; pilihannya di bottom sheet), peringatan bila
/// jenis berisiko di atas profil nasabah, lalu baris produk lima dulu dengan "Tampilkan lebih banyak/sedikit", atau
/// kondisi kosong. "Batalkan" selalu di bawah dan mengakhiri form.
@MainActor
struct MutualFundCatalogSection: View {
    @Environment(\.locale) private var locale
    @Environment(\.designColors) private var colors
    let catalog: MutualFundCatalog
    let flow: MutualFundFlow
    /// Membuka bottom sheet jenis reksa dana atau mata uang.
    let onChoose: (MutualFundChoiceField) -> Void

    var body: some View {
        VStack(alignment: .leading, spacing: FigmaSize.spacingLarge.scaledToArtwork) {
            products
            FilledButton(
                title: String(ChatCopy.mutualFundCancel, locale: locale), variant: .outlined, onTap: flow.cancel
            )
            .accessibilityIdentifier(ChatElementIdentifier.mutualFundCancel)
        }
    }

    @ViewBuilder
    private var products: some View {
        switch catalog.products {
        case .loading:
            IntentCardLoading()
        case .loaded:
            let listing = catalog.listing
            choiceFields
            productList(listing)
        case .failed:
            MutualFundFailure(message: .mutualFundProductsFailed, onRetry: flow.retryProducts)
        }
    }

    /// Satu label "Pilih Kategori"; mata uang selebar isinya, jenis mengisi sisa lebar.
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
                .fixedSize(horizontal: true, vertical: false)
                .accessibilityIdentifier(ChatElementIdentifier.mutualFundCurrency)
            }
        }
    }

    @ViewBuilder
    private func productList(_ listing: MutualFundListing) -> some View {
        if listing.matching.isEmpty {
            EmptyState(
                title: String(ChatCopy.mutualFundEmptyTitle, locale: locale),
                message: String(ChatCopy.mutualFundEmpty, locale: locale)
            ) {
                // TODO: Ganti dengan ilustrasi Figma "Produk Tidak Tersedia"; sementara lingkaran abu-abu.
                Circle().fill(colors.colorsSurfaceSelected)
            }
            .accessibilityIdentifier(ChatElementIdentifier.mutualFundEmpty)
        } else {
            VStack(alignment: .leading, spacing: .zero) {
                Text(String(ChatCopy.mutualFundChooseProduct, locale: locale))
                    .designFont(.body)
                    .foregroundColor(colors.colorsTextSecondary)
                    .fixedSize(horizontal: false, vertical: true)
                if catalog.isAboveRiskProfile {
                    riskWarning
                }
                ForEach(listing.visible) { product in
                    productRow(product)
                }
            }
        }
        lengthToggle(listing)
    }

    /// TODO: Copy dan warna sementara; copy di sketch belum benar (kata user 2 Des 2026).
    private var riskWarning: some View {
        Text(String(ChatCopy.mutualFundRiskWarning, locale: locale))
            .designFont(.captionStrong)
            .foregroundColor(colors.colorsTextPrimaryDark)
            .multilineTextAlignment(.center)
            .fixedSize(horizontal: false, vertical: true)
            .padding(FigmaSize.spacingMedium.scaledToArtwork)
            .frame(maxWidth: .infinity)
            .cardStyle(isOutlined: false, isElevated: false, fillColor: colors.colorsSurfaceWarning)
            .padding(.top, FigmaSize.spacingMedium.scaledToArtwork)
            .accessibilityIdentifier(ChatElementIdentifier.mutualFundRiskWarning)
    }

    @ViewBuilder
    private func lengthToggle(_ listing: MutualFundListing) -> some View {
        if listing.isExpandable {
            FilledButton(
                title: String(ChatCopy.mutualFundShowMore, locale: locale),
                variant: .outlined,
                onTap: flow.expandProducts
            )
            .accessibilityIdentifier(ChatElementIdentifier.mutualFundSeeAll)
        } else if listing.isCollapsible {
            FilledButton(
                title: String(ChatCopy.mutualFundShowLess, locale: locale),
                variant: .outlined,
                onTap: flow.collapseProducts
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
