//
//  MutualFundDocumentFixture.swift
//  TanyaAITests
//
//  Created by Wendra on 15/12/26.
//

import Foundation

@testable import TanyaAI

/// Kartu reksa dana dengan folder salinan dokumen miliknya sendiri.
@MainActor
struct MutualFundDocumentFixture {
    let flow: MutualFundFlow
    let service: MutualFundServiceDouble
    let folder: URL
}
