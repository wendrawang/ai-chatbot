//
//  SandboxMutualFundGroup.swift
//  TanyaAISandboxApp
//
//  Created by Wendra on 2/12/26.
//

import Foundation
import TanyaAI

/// Satu tipe produk dummy: awalan nama, jumlah produk, dan NAB dasar.
struct SandboxMutualFundGroup {
    let category: MutualFundCategory
    let prefix: String
    let count: Int
    let basePrice: Decimal
}
