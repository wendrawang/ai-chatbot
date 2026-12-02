//
//  MutualFundCatalog.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Langkah pilih produk: jenis reksa dana, mata uang, lalu produk sesuai urutan BE (lima dulu, sisanya lewat "Tampilkan
/// lebih banyak", dan bisa ditutup lagi). Mata uang selalu satu yang terpilih (tanpa "Semua"), diambil dari produk
/// jenis yang tampil; ganti jenis menutup daftar panjang dan mempertahankan mata uang hanya bila jenis baru juga
/// memilikinya.
struct MutualFundCatalog: Equatable {
    var products = MutualFundLoad<[MutualFundProduct]>.loading
    private(set) var isExpanded = false
    /// Nil = mata uang pertama jenis yang tampil.
    private var chosenCurrency: String?
    /// Nil = jenis pertama di daftar BE.
    private var chosenCategory: String?

    /// Nama jenis dari BE, dikelompokkan dari daftar produk; urutan = kemunculan pertama di daftar BE.
    var categories: [String] {
        var seen = Set<String>()
        return allProducts.map(\.category).filter { seen.insert($0).inserted }
    }

    var category: String? {
        guard let chosenCategory, categories.contains(chosenCategory) else { return categories.first }
        return chosenCategory
    }

    var currency: String? {
        guard let chosenCurrency, currencies.contains(chosenCurrency) else { return currencies.first }
        return chosenCurrency
    }

    /// Produk jenis dan mata uang terpilih, urutan BE dipertahankan.
    var matchingProducts: [MutualFundProduct] {
        // Dibaca sekali: `currency` menyusun ulang daftar mata uang setiap dipanggil.
        let currency = currency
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

    mutating func select(_ category: String) {
        guard category != self.category else { return }
        chosenCategory = category
        isExpanded = false
        guard let chosenCurrency, !currencies.contains(chosenCurrency) else { return }
        self.chosenCurrency = nil
    }

    mutating func selectCurrency(_ currency: String) {
        chosenCurrency = currency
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
