//
//  MutualFundSheetRequest.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

/// Bottom sheet yang diminta kartu reksa dana; baris chat memetakannya ke `ChatSheet` milik pesan kartu.
enum MutualFundSheetRequest: Equatable {
    case choices(MutualFundChoiceField)
    case terms
    /// Konfirmasi dari ringkasan pembelian sebelum validasi.
    case confirmation
    case pin
}
