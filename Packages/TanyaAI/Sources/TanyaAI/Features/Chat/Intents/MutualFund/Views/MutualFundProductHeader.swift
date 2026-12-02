//
//  MutualFundProductHeader.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import DesignKit
import SwiftUI

/// Kepala langkah pembelian: logo produk (atau inisial di lingkaran merah bila logo tidak ada), nama, jenis, dan risiko
/// dengan "Sesuai/Tidak Sesuai" dari field BE.
@MainActor
struct MutualFundProductHeader: View {
    @Environment(\.locale) private var locale
    @Environment(\.designColors) private var colors
    let product: MutualFundProduct

    var body: some View {
        HStack(alignment: .top, spacing: FigmaSize.spacingMedium.scaledToArtwork) {
            RemoteImage(url: product.logoURL, pointSize: logoSize) {
                initials
            } fallback: {
                initials
            }
            .frame(width: logoSize, height: logoSize)
            .clipShape(Circle())
            .accessibilityHidden(true)
            VStack(alignment: .leading, spacing: FigmaSize.spacingSmall.scaledToArtwork) {
                Text(product.name)
                    .designFont(.bodyStrong)
                    .foregroundColor(colors.colorsTextPrimaryDark)
                Text(categoryName)
                    .designFont(.caption)
                    .foregroundColor(colors.colorsTextSecondary)
                Text(risk)
                    .designFont(.caption)
                    .foregroundColor(colors.colorsTextSecondary)
            }
            .fixedSize(horizontal: false, vertical: true)
        }
        .frame(maxWidth: .infinity, alignment: .leading)
        .accessibilityElement(children: .combine)
    }

    /// TODO: Konfirmasi sumber inisial dengan UX (sketch "MO" untuk "Manulife Saham Andalan"); sementara huruf awal
    /// dua kata pertama nama produk.
    private var initials: some View {
        Text(MutualFundFormat.initials(of: product.name))
            .designFont(.captionStrong)
            .foregroundColor(colors.colorsTextPrimaryLight)
            .frame(width: logoSize, height: logoSize)
            .background(Circle().fill(colors.colorsButtonActive))
    }
}

// MARK: - Helpers

private extension MutualFundProductHeader {
    var logoSize: CGFloat { CustomSizes.Logo.size.scaledToArtwork }

    var categoryName: String {
        String(
            format: String(ChatCopy.mutualFundCategoryName, locale: locale),
            locale: locale,
            String(product.category.title, locale: locale)
        )
    }

    var risk: String {
        let copy = product.isAboveRiskProfile ? ChatCopy.mutualFundRiskUnsuitable : .mutualFundRiskSuitable
        return String(format: String(copy, locale: locale), locale: locale, product.riskLabel)
    }
}
