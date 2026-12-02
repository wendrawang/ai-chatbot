//
//  MutualFundChoiceSheet.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import DesignKit
import SwiftUI

/// Isi bottom sheet jenis reksa dana, mata uang, atau sumber dana: satu pilihan, sama seperti Format di Surat
/// Referensi. Ketukan langsung memilih dan menutup sheet. Jenis hanya yang punya produk; mata uang diawali "Semua";
/// rekening diambil dari host saat sheet dibuka.
@MainActor
struct MutualFundChoiceSheet: View {
    @Environment(\.locale) private var locale
    @ObservedObject var flow: MutualFundFlow
    let field: MutualFundChoiceField
    let onClose: () -> Void

    var body: some View {
        content
            .task {
                guard field == .account else { return }
                await flow.loadAccounts()
            }
    }

    /// Daftar rekening diambil saat sheet dibuka: nil = spinner `OptionList`, gagal = coba lagi.
    @ViewBuilder
    private var content: some View {
        if field == .account, flow.accountOptions == .failed {
            MutualFundFailure(message: .mutualFundAccountsFailed) {
                Task { await flow.loadAccounts() }
            }
            .padding(FigmaSize.spacingLarge.scaledToArtwork)
        } else {
            OptionList(title: title, items: items, selectedIDs: [selectedID]) { ids in
                if let id = ids.first {
                    select(id)
                }
                onClose()
            }
        }
    }
}

// MARK: - Helpers

private extension MutualFundChoiceSheet {
    var catalog: MutualFundCatalog { flow.state.catalog }

    var title: String {
        switch field {
        case .category:
            return String(ChatCopy.mutualFundCategory, locale: locale)
        case .currency:
            return String(ChatCopy.mutualFundCurrency, locale: locale)
        case .account:
            return String(ChatCopy.mutualFundAccount, locale: locale)
        }
    }

    var items: [OptionItem]? {
        switch field {
        case .category:
            return catalog.categories.map {
                OptionItem(id: Self.optionID(of: $0), title: String($0.title, locale: locale))
            }
        case .currency:
            let all = OptionItem(
                id: Self.allCurrenciesID, title: String(ChatCopy.mutualFundCurrencyAll, locale: locale))
            return [all] + catalog.currencies.map { OptionItem(id: $0, title: $0) }
        case .account:
            return flow.accountOptions?.value?.map { OptionItem(id: $0.id, title: $0.title, subtitle: $0.subtitle) }
        }
    }

    var selectedID: String {
        switch field {
        case .category:
            return catalog.category.map(Self.optionID(of:)) ?? String()
        case .currency:
            return catalog.currency ?? Self.allCurrenciesID
        case .account:
            return (flow.state.purchase?.account.value ?? nil)?.id ?? String()
        }
    }

    /// Id teknis "Semua"; kode mata uang dari BE tidak pernah kosong.
    static let allCurrenciesID = String()

    /// Id pilihan jenis untuk `OptionList`; teknis, tidak tampil.
    static func optionID(of category: MutualFundCategory) -> String {
        String(describing: category)
    }

    func select(_ id: String) {
        switch field {
        case .category:
            guard let category = catalog.categories.first(where: { Self.optionID(of: $0) == id }) else { return }
            flow.select(category)
        case .currency:
            flow.selectCurrency(id == Self.allCurrenciesID ? nil : id)
        case .account:
            flow.selectAccount(id)
        }
    }
}
