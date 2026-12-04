//
//  MutualFundReceipt.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Hasil pembelian dari host setelah PIN dan ACK berhasil. `successID` dikirim package ke chat-gateway
/// (`success-id`) dan dipakai lagi untuk membuka bukti transaksi di host.
public struct MutualFundReceipt: Equatable, Sendable {
    public let successID: String
    public let transactionDate: Date

    public init(successID: String, transactionDate: Date) {
        self.successID = successID
        self.transactionDate = transactionDate
    }
}
