//
//  MutualFundStep.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

/// Langkah form pembelian. Nilai = nomor langkah di penghitung "n/total".
/// TODO: Langkah 3 sampai 5 belum final; sementara "Lanjut" di langkah 2 menampilkan teks segera hadir.
enum MutualFundStep: Int {
    case chooseProduct = 1
    case productDetail = 2

    /// Jumlah langkah seluruh form, termasuk yang belum dibangun.
    static let total = 5
}
