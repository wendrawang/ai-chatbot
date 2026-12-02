//
//  MutualFundLoad.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

/// Status satu request service host di kartu reksa dana.
enum MutualFundLoad<Value: Equatable>: Equatable {
    case loading
    case loaded(Value)
    /// Gagal; kartu menampilkan "Coba lagi" untuk bagian ini saja.
    case failed

    var value: Value? {
        guard case .loaded(let value) = self else { return nil }
        return value
    }
}
