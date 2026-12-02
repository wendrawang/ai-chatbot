//
//  MutualFundCatalog.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Langkah pilih produk: jenis reksa dana, mata uang, lalu produk sesuai urutan BE (lima dulu, sisanya lewat "Tampilkan
/// lebih banyak", dan bisa ditutup lagi). Pilihan mata uang diambil dari produk jenis yang tampil; ganti jenis menutup
/// daftar panjang dan mempertahankan mata uang hanya bila jenis baru juga memilikinya.
struct MutualFundCatalog: Equatable {
    var products = MutualFundLoad<[MutualFundProduct]>.loading
    /// Nil = semua mata uang.
    private(set) var currency: String?
    private(set) var isExpanded = false
    /// Nil = jenis pertama yang punya produk.
    private var chosenCategory: MutualFundCategory?

    /// Jenis yang punya produk, urut sesuai `MutualFundCategory.allCases`.
    var categories: [MutualFundCategory] {
        let available = Set(allProducts.map(\.category))
        return MutualFundCategory.allCases.filter(available.contains)
    }

    var category: MutualFundCategory? {
        guard let chosenCategory, categories.contains(chosenCategory) else { return categories.first }
        return chosenCategory
    }

    /// Produk jenis dan mata uang terpilih, urutan BE dipertahankan.
    var matchingProducts: [MutualFundProduct] {
        guard let currency else { return categoryProducts }
        return categoryProducts.filter { $0.currency == currency }
    }

    /// Satu kali filter untuk satu tampilan; tampilan membaca semua kebutuhannya dari sini.
    var listing: MutualFundListing {
        MutualFundListing(matching: matchingProducts, isExpanded: isExpanded)
    }

    var visibleProducts: [MutualFundProduct] { listing.visible }

    var isExpandable: Bool { listing.isExpandable }

    /// Pilihan mata uang dari produk jenis ini, urut abjad.
    var currencies: [String] {
        Array(Set(categoryProducts.map(\.currency))).sorted { $0.localizedStandardCompare($1) == .orderedAscending }
    }

    mutating func select(_ category: MutualFundCategory) {
        guard category != self.category else { return }
        chosenCategory = category
        isExpanded = false
        guard let currency, !currencies.contains(currency) else { return }
        self.currency = nil
    }

    /// Nil = semua mata uang.
    mutating func selectCurrency(_ currency: String?) {
        self.currency = currency
    }

    mutating func expand() {
        isExpanded = true
    }

    mutating func collapse() {
        isExpanded = false
    }

    /// Jenis yang tampil punya produk berisiko di atas profil nasabah (field BE per produk).
    var isAboveRiskProfile: Bool {
        categoryProducts.contains(where: \.isAboveRiskProfile)
    }
}

// MARK: - Helpers

private extension MutualFundCatalog {
    var allProducts: [MutualFundProduct] { products.value ?? [] }

    var categoryProducts: [MutualFundProduct] {
        guard let category else { return [] }
        return allProducts.filter { $0.category == category }
    }
}
