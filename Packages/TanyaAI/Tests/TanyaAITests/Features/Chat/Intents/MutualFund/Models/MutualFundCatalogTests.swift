//
//  MutualFundCatalogTests.swift
//  TanyaAITests
//
//  Created by Wendra on 2/12/26.
//

import Foundation
import Testing

@testable import TanyaAI

/// Langkah pilih produk: pilihan hanya untuk jenis yang ada, urutan BE dipertahankan, lima produk dulu, dan mata uang
/// dipertahankan saat ganti jenis hanya bila jenis baru memilikinya.
struct MutualFundCatalogTests {
    @Test
    func categoriesFollowCaseOrderAndSkipEmptyOnes() {
        let catalog = makeCatalog()
        #expect(catalog.categories == [.moneyMarket, .equity])
        #expect(catalog.category == .moneyMarket)
    }

    @Test
    func showsFiveProductsInBackendOrderUntilExpanded() {
        var catalog = makeCatalog()
        #expect(catalog.matchingProducts.map(\.id) == ["alpha", "bravo", "charlie", "delta", "echo", "foxtrot", "golf"])
        #expect(catalog.visibleProducts.count == MutualFundRules.previewCount)
        #expect(catalog.isExpandable)

        catalog.expand()
        #expect(catalog.visibleProducts.count == 7)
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
        catalog.select(.equity)
        #expect(catalog.isAboveRiskProfile)
    }

    @Test
    func shortListIsNotExpandable() {
        var catalog = makeCatalog()
        catalog.select(.equity)
        #expect(catalog.visibleProducts.map(\.id) == ["hotel"])
        #expect(!catalog.isExpandable)
    }

    @Test
    func currencyNarrowsTheList() {
        var catalog = makeCatalog()
        #expect(catalog.currencies == ["IDR", "USD"])
        catalog.selectCurrency("USD")
        #expect(catalog.matchingProducts.map(\.id) == ["golf"])
        catalog.selectCurrency(nil)
        #expect(catalog.matchingProducts.count == 7)
    }

    @Test
    func changingCategoryClosesTheLongList() {
        var catalog = makeCatalog()
        catalog.expand()
        catalog.select(.equity)
        catalog.select(.moneyMarket)
        #expect(!catalog.isExpanded)
    }

    @Test
    func currencySurvivesACategoryThatAlsoHasIt() {
        var catalog = makeCatalog()
        catalog.selectCurrency("IDR")
        catalog.select(.equity)
        #expect(catalog.currency == "IDR")

        catalog.select(.moneyMarket)
        catalog.selectCurrency("USD")
        catalog.select(.equity)
        #expect(catalog.currency == nil, "saham tidak punya produk USD")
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
