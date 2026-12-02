//
//  MutualFundReview.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

/// Langkah detail produk. Kepala kartu memakai data produk dari daftar, jadi langsung tampil selama detail dan grafik
/// masih diambil.
struct MutualFundReview: Equatable {
    let product: MutualFundProduct
    var detail = MutualFundLoad<MutualFundDetail>.loading
    var period = MutualFundPeriod.initial
    var chart = MutualFundLoad<MutualFundChart>.loading
    /// "Lanjut" sudah diketuk; langkah berikutnya belum ada.
    var isComingSoonShown = false
}
