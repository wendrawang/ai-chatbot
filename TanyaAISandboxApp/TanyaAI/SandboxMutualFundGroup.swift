//
//  SandboxMutualFundGroup.swift
//  TanyaAISandboxApp
//
//  Created by Wendra on 2/12/26.
//

import Foundation
import TanyaAI

/// Satu jenis produk dummy: nama jenis seperti dari BE, awalan nama, jumlah produk, NAB dasar, label metrik dan
/// risiko (profil risiko di detail), serta apakah di atas profil risiko nasabah.
struct SandboxMutualFundGroup {
    let category: String
    let prefix: String
    let count: Int
    let basePrice: Double
    let metricLabel: String
    let riskLabel: String
    let isAboveRiskProfile: Bool
}
