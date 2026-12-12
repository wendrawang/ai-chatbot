//
//  MutualFundOutcome.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

/// Akhir form: dibatalkan dari langkah pertama, atau pembelian berhasil dengan bukti dari host.
enum MutualFundOutcome: Equatable {
    case cancelled
    case purchased(MutualFundReceipt)
}
