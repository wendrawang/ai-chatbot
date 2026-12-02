//
//  MutualFundCatalogTests.swift
//  TanyaAITests
//
//  Created by Wendra on 2/12/26.
//

import Foundation
import Testing

@testable import TanyaAI

/// Langkah pilih produk: pilihan hanya untuk jenis yang ada, lima produk dulu, filter dan urutan di app, ganti jenis
/// mengosongkan filter.
struct MutualFundCatalogTests {
    @Test
    func categoriesFollowCaseOrderAndSkipEmptyOnes() {
        let catalog = makeCatalog()
        #expect(catalog.categories == [.moneyMarket, .equity])
        #expect(catalog.category == .moneyMarket)
    }

    @Test
    func showsFiveProductsUntilExpanded() {
        var catalog = makeCatalog()
        #expect(catalog.matchingProducts.count == 7)
        #expect(catalog.visibleProducts.count == MutualFundRules.previewCount)
        #expect(catalog.isExpandable)

        catalog.expand()
        #expect(catalog.visibleProducts.count == 7)
        #expect(!catalog.isExpandable)
    }

    @Test
    func shortListIsNotExpandable() {
        var catalog = makeCatalog()
        catalog.select(.equity)
        #expect(catalog.visibleProducts.map(\.id) == ["hotel"])
        #expect(!catalog.isExpandable)
    }

    @Test
    func filtersCombineManagersAndCurrency() {
        var catalog = makeCatalog()
        catalog.toggleManager("Manajer A")
        #expect(catalog.matchingProducts.allSatisfy { $0.manager == "Manajer A" })
        #expect(catalog.matchingProducts.count == 4)

        catalog.selectCurrency("USD")
        #expect(catalog.matchingProducts.map(\.id) == ["golf"])

        catalog.toggleManager("Manajer A")
        catalog.selectCurrency(nil)
        #expect(catalog.matchingProducts.count == 7)
    }

    @Test
    func filterChoicesComeFromTheChosenCategory() {
        var catalog = makeCatalog()
        #expect(catalog.managers == ["Manajer A", "Manajer B"])
        #expect(catalog.currencies == ["IDR", "USD"])

        catalog.select(.equity)
        #expect(catalog.managers == ["Manajer C"])
        #expect(catalog.currencies == ["IDR"])
    }

    @Test
    func changingCategoryResetsFilterAndExpansion() {
        var catalog = makeCatalog()
        catalog.toggleManager("Manajer A")
        catalog.expand()
        catalog.select(.equity)
        catalog.select(.moneyMarket)

        #expect(catalog.filter == MutualFundFilter())
        #expect(!catalog.isExpanded)
        #expect(catalog.matchingProducts.count == 7)
    }

    @Test
    func currencySurvivesACategoryThatAlsoHasIt() {
        var catalog = makeCatalog()
        catalog.selectCurrency("IDR")
        catalog.select(.equity)
        #expect(catalog.filter.currency == "IDR")

        catalog.select(.moneyMarket)
        catalog.selectCurrency("USD")
        catalog.select(.equity)
        #expect(catalog.filter.currency == nil, "saham tidak punya produk USD")
        #expect(catalog.matchingProducts.map(\.id) == ["hotel"])
    }

    @Test
    func selectingTheSameCategoryKeepsTheFilter() {
        var catalog = makeCatalog()
        catalog.toggleManager("Manajer A")
        catalog.select(.moneyMarket)
        #expect(catalog.filter.managers == ["Manajer A"])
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
