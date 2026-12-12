//
//  MutualFundDetailContextDouble.swift
//  TanyaAITests
//
//  Created by Wendra on 9/12/26.
//

@testable import TanyaAI

/// Data host tiruan dari detail produk; `productID` menandai produk asal supaya test tahu data mana yang diteruskan.
struct MutualFundDetailContextDouble: MutualFundDetailContext {
    let productID: String
}
