//
//  MutualFundRiskProfile.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

/// Profil risiko nasabah dari host, mis. "Moderat". Ditampilkan apa adanya.
public struct MutualFundRiskProfile: Equatable, Sendable {
    public let name: String

    public init(name: String) {
        self.name = name
    }
}
