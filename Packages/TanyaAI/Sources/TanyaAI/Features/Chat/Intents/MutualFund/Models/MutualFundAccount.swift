//
//  MutualFundAccount.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

/// Rekening sumber dana dari API host, mis. "Tanda 360 - 2345 5678 2386". `subtitle` opsional (mis. saldo).
public struct MutualFundAccount: Identifiable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let subtitle: String?

    public init(id: String, title: String, subtitle: String? = nil) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
    }
}
