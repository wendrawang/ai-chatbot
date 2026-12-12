//
//  IntentCardStage.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

/// Fase kartu bertahap milik intent: menunggu validasi host, disembunyikan karena validasi gagal (host menampilkan
/// alasannya sendiri), atau siap dipakai.
enum IntentCardStage: Equatable {
    case validating
    case hidden
    case ready
}
