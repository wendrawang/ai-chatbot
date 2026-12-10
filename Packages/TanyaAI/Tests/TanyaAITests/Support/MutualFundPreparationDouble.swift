//
//  MutualFundPreparationDouble.swift
//  TanyaAITests
//
//  Created by Wendra on 9/12/26.
//

@testable import TanyaAI

/// Hasil pemeriksaan tiruan; `number` = urutan panggilan `prepare` yang menghasilkannya.
struct MutualFundPreparationDouble: MutualFundPreparation {
    let number: Int
}
