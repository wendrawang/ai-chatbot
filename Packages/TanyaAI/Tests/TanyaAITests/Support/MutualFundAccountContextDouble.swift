//
//  MutualFundAccountContextDouble.swift
//  TanyaAITests
//
//  Created by Wendra on 11/12/26.
//

@testable import TanyaAI

/// Data host tiruan dari daftar rekening; `accountID` menandai rekening asal supaya test tahu data mana yang
/// diteruskan.
struct MutualFundAccountContextDouble: MutualFundAccountContext {
    let accountID: String
}
