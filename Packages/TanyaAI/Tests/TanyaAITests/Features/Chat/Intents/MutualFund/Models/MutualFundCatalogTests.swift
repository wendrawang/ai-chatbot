//
//  MutualFundCatalogTests.swift
//  TanyaAITests
//
//  Created by Wendra on 2/12/26.
//

import Foundation
import Testing

@testable import TanyaAI

/// Langkah pilih produk dari satu daftar penuh BE: jenis dikelompokkan dari nama jenis tiap produk, urutan BE
/// dipertahankan, lima produk dulu, dan mata uang dipertahankan saat ganti jenis hanya bila jenis baru memilikinya.
struct MutualFundCatalogTests {
    @Test
    func categoriesComeFromProductsInBackendOrder() {
        let catalog = makeCatalog()
        #expect(catalog.categories == ["Pasar Uang", "Saham"])
        #expect(catalog.category == "Pasar Uang")
    }

    /// Daftar BE bercampur jenis: jenis muncul sekali sesuai kemunculan pertamanya, termasuk jenis yang belum pernah
    /// dikenal package, dan tiap jenis hanya berisi produknya sendiri.
    @Test
    func mixedBackendListIsGroupedByItsCategoryNames() {
        var catalog = MutualFundCatalog()
        catalog.products = .loaded([
            MutualFundFixture.product(id: "s1", name: "Saham 1", category: "Saham", nav: 1, percent: 1),
            MutualFundFixture.product(id: "i1", name: "Indeks 1", category: "Indeks", nav: 1, percent: 1),
            MutualFundFixture.product(id: "s2", name: "Saham 2", category: "Saham", nav: 1, percent: 1),
            MutualFundFixture.product(id: "u1", name: "Uang 1", category: "Pasar Uang", nav: 1, percent: 1)
        ])

        #expect(catalog.categories == ["Saham", "Indeks", "Pasar Uang"])
        #expect(catalog.matchingProducts.map(\.id) == ["s1", "s2"])
        catalog.select("Indeks")
        #expect(catalog.matchingProducts.map(\.id) == ["i1"])
        catalog.select("Hilang")
        #expect(catalog.category == "Saham", "jenis yang tidak ada di daftar kembali ke jenis pertama")
    }

    @Test
    func showsFiveProductsInBackendOrderUntilExpanded() {
        var catalog = makeCatalog()
        #expect(catalog.matchingProducts.map(\.id) == ["alpha", "bravo", "charlie", "delta", "echo", "foxtrot"])
        #expect(catalog.visibleProducts.count == MutualFundRules.previewCount)
        #expect(catalog.isExpandable)

        catalog.expand()
        #expect(catalog.visibleProducts.count == 6)
        #expect(!catalog.isExpandable)
    }

    @Test
    func expandedListCanBeCollapsedAgain() {
        var catalog = makeCatalog()
        #expect(!catalog.listing.isCollapsible)
        catalog.expand()
        #expect(catalog.listing.isCollapsible)
        catalog.collapse()
        #expect(catalog.visibleProducts.count == MutualFundRules.previewCount)
        #expect(!catalog.listing.isCollapsible)
    }

    /// Peringatan risiko mengikuti flag BE dari produk di jenis yang sedang dipilih.
    @Test
    func riskWarningFollowsTheChosenCategory() {
        var catalog = makeCatalog()
        #expect(!catalog.isAboveRiskProfile)
        catalog.select("Saham")
        #expect(catalog.isAboveRiskProfile)
    }

    @Test
    func shortListIsNotExpandable() {
        var catalog = makeCatalog()
        catalog.select("Saham")
        #expect(catalog.visibleProducts.map(\.id) == ["hotel"])
        #expect(!catalog.isExpandable)
    }

    /// Tanpa pilihan "Semua": mata uang pertama jenis itu terpilih sejak awal dan daftar selalu satu mata uang.
    @Test
    func oneCurrencyIsAlwaysChosen() {
        var catalog = makeCatalog()
        #expect(catalog.currencies == ["IDR", "USD"])
        #expect(catalog.currency == "IDR")
        #expect(!catalog.matchingProducts.contains { $0.currency != "IDR" })
        catalog.selectCurrency("USD")
        #expect(catalog.matchingProducts.map(\.id) == ["golf"])
    }

    @Test
    func changingCategoryClosesTheLongList() {
        var catalog = makeCatalog()
        catalog.expand()
        catalog.select("Saham")
        catalog.select("Pasar Uang")
        #expect(!catalog.isExpanded)
    }

    @Test
    func currencySurvivesACategoryThatAlsoHasIt() {
        var catalog = makeCatalog()
        catalog.selectCurrency("IDR")
        catalog.select("Saham")
        #expect(catalog.currency == "IDR")

        catalog.select("Pasar Uang")
        catalog.selectCurrency("USD")
        catalog.select("Saham")
        #expect(catalog.currency == "IDR", "saham tidak punya produk USD, jadi kembali ke mata uang pertama")
        #expect(catalog.matchingProducts.map(\.id) == ["hotel"])
    }

    @Test
    func noProductsMeansNoCategories() {
        var catalog = MutualFundCatalog()
        #expect(catalog.categories.isEmpty)
        catalog.products = .loaded([])
        #expect(catalog.category == nil)
        #expect(catalog.visibleProducts.isEmpty)
    }
}

// MARK: - Helpers

private extension MutualFundCatalogTests {
    func makeCatalog() -> MutualFundCatalog {
        var catalog = MutualFundCatalog()
        catalog.products = .loaded(MutualFundFixture.products)
        return catalog
    }
}
