//
//  MutualFundStage.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

/// Fase kartu: menunggu validasi, disembunyikan karena validasi gagal, atau siap dipakai.
enum MutualFundStage: Equatable {
    case validating
    case hidden
    case ready
}
