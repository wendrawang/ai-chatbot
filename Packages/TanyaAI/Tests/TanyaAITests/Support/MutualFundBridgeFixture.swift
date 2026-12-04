//
//  MutualFundBridgeFixture.swift
//  TanyaAITests
//
//  Created by Wendra on 2/12/26.
//

@testable import TanyaAI

/// Bridge dengan service reksa dana tiruan beserta transport-nya, untuk memeriksa PIN dan `success-id`.
struct MutualFundBridgeFixture {
    let transport: FakeChatTransport
    let service: MutualFundServiceDouble
    let bridge: TanyaAIBridge
}
