//
//  MutualFundPreparationResponse.swift
//  TanyaAI
//
//  Created by Wendra on 10/12/26.
//

/// Jawaban `MutualFundService.prepare`: teks konfirmasi dari ringkasan pembelian yang harus disetujui nasabah sebelum
/// validasi, dan data host untuk langkah berikutnya. Package hanya membaca `confirmation`; `preparation` diteruskan
/// apa adanya.
public struct MutualFundPreparationResponse {
    /// Teks sheet konfirmasi; nil, kosong, atau hanya spasi/baris baru = tanpa sheet, validasi langsung
    /// berjalan.
    public let confirmation: String?
    public let preparation: any MutualFundPreparation

    public init(confirmation: String?, preparation: any MutualFundPreparation) {
        self.confirmation = confirmation
        self.preparation = preparation
    }
}
