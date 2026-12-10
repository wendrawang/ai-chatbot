//
//  MutualFundPreparationResponse.swift
//  TanyaAI
//
//  Created by Wendra on 10/12/26.
//

/// Jawaban `MutualFundService.prepare`: tips dari ringkasan pembelian yang harus disetujui nasabah sebelum validasi,
/// dan data host untuk langkah berikutnya. Package hanya membaca `tips`; `preparation` diteruskan apa adanya.
public struct MutualFundPreparationResponse {
    /// Teks tips untuk sheet konfirmasi; nil, kosong, atau hanya spasi/baris baru = tanpa sheet, validasi langsung
    /// berjalan.
    public let tips: String?
    public let preparation: any MutualFundPreparation

    public init(tips: String?, preparation: any MutualFundPreparation) {
        self.tips = tips
        self.preparation = preparation
    }
}
