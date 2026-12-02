//
//  MutualFundFilterPanel.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import DesignKit
import SwiftUI

/// Isi "Urutkan dan filter" yang terbuka di dalam kartu: satu urutan (radio), lalu manajer investasi dan mata uang
/// (centang, boleh lebih dari satu). Pilihan langsung berlaku tanpa tombol simpan.
@MainActor
struct MutualFundFilterPanel: View {
    @Environment(\.locale) private var locale
    @Environment(\.designColors) private var colors
    let catalog: MutualFundCatalog
    let flow: MutualFundFlow

    var body: some View {
        VStack(alignment: .leading, spacing: FigmaSize.spacingLarge.scaledToArtwork) {
            group(.mutualFundSort) {
                ForEach(MutualFundSort.allCases, id: \.self) { sort in
                    OptionRow(
                        item: OptionItem(id: sort.rawValue, title: String(sort.title, locale: locale)),
                        mode: .single,
                        isSelected: catalog.sort == sort
                    ) { flow.sort(by: sort) }
                }
            }
            group(.mutualFundManager) {
                ForEach(catalog.managers, id: \.self) { manager in
                    OptionRow(
                        item: OptionItem(id: manager, title: manager),
                        mode: .multiple,
                        isSelected: catalog.filter.managers.contains(manager)
                    ) { flow.toggleManager(manager) }
                }
            }
            group(.mutualFundCurrency) {
                ForEach(catalog.currencies, id: \.self) { currency in
                    OptionRow(
                        item: OptionItem(id: currency, title: currency),
                        mode: .multiple,
                        isSelected: catalog.filter.currencies.contains(currency)
                    ) { flow.toggleCurrency(currency) }
                }
            }
        }
        .padding(.bottom, FigmaSize.spacingMedium.scaledToArtwork)
    }

    private func group(_ title: ChatCopy, @ViewBuilder rows: () -> some View) -> some View {
        VStack(alignment: .leading, spacing: .zero) {
            Text(String(title, locale: locale))
                .designFont(.bodyStrong)
                .foregroundColor(colors.colorsTextPrimaryDark)
                .accessibilityAddTraits(.isHeader)
            rows()
        }
    }
}
