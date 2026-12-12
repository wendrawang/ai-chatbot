//
//  MutualFundStatusKind.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

/// Isi kartu status reksa dana: dibatalkan, berhasil di halaman ini (dengan tanggal transaksi), berhasil dari
/// history (tanpa tanggal), atau pernah dibuka tanpa selesai.
enum MutualFundStatusKind: Equatable {
    case cancelled
    case purchased(MutualFundReceipt)
    case purchasedInHistory
    case opened
}
