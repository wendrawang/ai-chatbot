//
//  MutualFundCategorySheet.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import DesignKit
import SwiftUI

/// Isi bottom sheet jenis reksa dana: satu pilihan, sama seperti Format di Surat Referensi. Ketukan langsung memilih
/// dan menutup sheet. Hanya jenis yang punya produk yang tampil.
@MainActor
struct MutualFundCategorySheet: View {
    @Environment(\.locale) private var locale
    @ObservedObject var flow: MutualFundFlow
    let onClose: () -> Void

    var body: some View {
        OptionList(
            title: String(ChatCopy.mutualFundCategory, locale: locale),
            items: categories.map { OptionItem(id: Self.optionID(of: $0), title: String($0.title, locale: locale)) },
            selectedIDs: flow.state.catalog.category.map { [Self.optionID(of: $0)] } ?? []
        ) { ids in
            if let category = categories.first(where: { ids.contains(Self.optionID(of: $0)) }) {
                flow.select(category)
            }
            onClose()
        }
    }
}

// MARK: - Helpers

private extension MutualFundCategorySheet {
    var categories: [MutualFundCategory] { flow.state.catalog.categories }

    /// Id pilihan untuk `OptionList`; teknis, tidak tampil.
    static func optionID(of category: MutualFundCategory) -> String {
        String(describing: category)
    }
}
