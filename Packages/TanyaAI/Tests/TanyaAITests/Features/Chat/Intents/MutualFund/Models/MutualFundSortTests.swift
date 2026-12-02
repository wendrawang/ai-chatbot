//
//  MutualFundSortTests.swift
//  TanyaAITests
//
//  Created by Wendra on 2/12/26.
//

import Foundation
import Testing

@testable import TanyaAI

/// Nama A–Z naik; angka dari yang terbesar; nilai sama diurutkan menurut nama.
struct MutualFundSortTests {
    @Test(
        arguments: [
            (MutualFundSort.name, ["alpha", "bravo", "charlie"]),
            (.annualReturn, ["alpha", "bravo", "charlie"]),
            (.netAssetValue, ["bravo", "charlie", "alpha"]),
            (.managedAssets, ["bravo", "charlie", "alpha"])
        ])
    func ordersProducts(sort: MutualFundSort, expected: [String]) {
        let products = [
            MutualFundFixture.product(
                id: "charlie",
                name: "Charlie",
                manager: "M",
                nav: 1_500,
                annualReturn: 1,
                managedAssets: 300
            ),
            MutualFundFixture.product(
                id: "alpha",
                name: "Alpha",
                manager: "M",
                nav: 1_000,
                annualReturn: 3,
                managedAssets: 200
            ),
            MutualFundFixture.product(id: "bravo", name: "Bravo", manager: "M", nav: 2_000, annualReturn: 2)
        ]
        #expect(sort.ordered(products).map(\.id) == expected)
    }

    @Test
    func equalValuesFallBackToName() {
        let products = [
            MutualFundFixture.product(id: "b", name: "Bravo", manager: "M", nav: 1, annualReturn: 2),
            MutualFundFixture.product(id: "a", name: "Alpha", manager: "M", nav: 1, annualReturn: 2)
        ]
        #expect(MutualFundSort.annualReturn.ordered(products).map(\.id) == ["a", "b"])
    }
}
