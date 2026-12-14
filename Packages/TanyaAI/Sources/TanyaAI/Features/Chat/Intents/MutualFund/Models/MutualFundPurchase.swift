//
//  MutualFundPurchase.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

/// Langkah pembelian: sumber dana, persetujuan syarat & ketentuan, dan pemeriksaan sebelum PIN. Nominal yang sedang
/// diketik tidak ada di sini (lihat `MutualFundFlow.amount`) supaya ketikan tidak mengukur ulang baris chat.
struct MutualFundPurchase: Equatable {
    let product: MutualFundProduct
    let detail: MutualFundDetail
    /// Rekening terpilih dari sheet sumber dana; nil = belum dipilih (tidak ada rekening bawaan).
    var account: MutualFundAccount?
    var isTermsAccepted = false
    /// Toggle "Sudah termasuk biaya transaksi"; nyala sejak awal seperti sketch, bisa diubah nasabah.
    var isFeeIncluded = true
    /// Pemeriksaan atau validasi sebelum PIN sedang berjalan; isi kartu terkunci dan Konfirmasi menjadi loading.
    var isPreparing = false
}
