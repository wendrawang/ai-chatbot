//
//  MutualFundTermsContextDouble.swift
//  TanyaAITests
//
//  Created by Wendra on 11/12/26.
//

@testable import TanyaAI

/// Data host tiruan dari S&K; `number` = urutan panggilan `terms()` supaya test tahu S&K mana yang diteruskan.
struct MutualFundTermsContextDouble: MutualFundTermsContext {
    let number: Int
}
