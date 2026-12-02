//
//  MutualFundCatalog.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Langkah pilih produk: jenis reksa dana, mata uang, urutan, filter manajer investasi, panel "Urutkan dan filter", dan
/// "Lihat semua". Pilihan mata uang dan manajer diambil dari produk jenis yang tampil, jadi ganti jenis mengosongkan
/// filter manajer, menutup "Lihat semua", dan mempertahankan mata uang hanya bila jenis baru juga memilikinya.
struct MutualFundCatalog: Equatable {
    var products = MutualFundLoad<[MutualFundProduct]>.loading
    var sort = MutualFundSort.name
    private(set) var filter = MutualFundFilter()
    var isFilterOpen = false
    private(set) var isExpanded = false
    /// Nil = jenis pertama yang punya produk.
    private var chosenCategory: MutualFundCategory?

    /// Tipe yang punya produk, urut sesuai `MutualFundCategory.allCases`.
    var categories: [MutualFundCategory] {
        let available = Set(allProducts.map(\.category))
        return MutualFundCategory.allCases.filter(available.contains)
    }

    var category: MutualFundCategory? {
        guard let chosenCategory, categories.contains(chosenCategory) else { return categories.first }
        return chosenCategory
    }

    /// Produk jenis ini yang lolos filter, sudah diurutkan.
    var matchingProducts: [MutualFundProduct] {
        sort.ordered(categoryProducts.filter(filter.matches))
    }

    /// Satu kali filter dan urut untuk satu tampilan; tampilan membaca semua kebutuhannya dari sini.
    var listing: MutualFundListing {
        MutualFundListing(matching: matchingProducts, isExpanded: isExpanded)
    }

    var visibleProducts: [MutualFundProduct] { listing.visible }

    var isExpandable: Bool { listing.isExpandable }

    /// Pilihan filter dari produk jenis ini, urut abjad.
    var managers: [String] { Self.uniqueSorted(categoryProducts.map(\.manager)) }

    var currencies: [String] { Self.uniqueSorted(categoryProducts.map(\.currency)) }

    mutating func select(_ category: MutualFundCategory) {
        guard category != self.category else { return }
        let currency = filter.currency
        chosenCategory = category
        filter = MutualFundFilter()
        isExpanded = false
        guard let currency, currencies.contains(currency) else { return }
        filter.selectCurrency(currency)
    }

    /// Nil = semua mata uang.
    mutating func selectCurrency(_ currency: String?) {
        filter.selectCurrency(currency)
    }

    mutating func toggleManager(_ manager: String) {
        filter.toggleManager(manager)
    }

    mutating func expand() {
        isExpanded = true
    }
}

// MARK: - Helpers

private extension MutualFundCatalog {
    var allProducts: [MutualFundProduct] { products.value ?? [] }

    var categoryProducts: [MutualFundProduct] {
        guard let category else { return [] }
        return allProducts.filter { $0.category == category }
    }

    static func uniqueSorted(_ values: [String]) -> [String] {
        Array(Set(values)).sorted { $0.localizedStandardCompare($1) == .orderedAscending }
    }
}
