//
//  MutualFundState.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

/// Semua yang ditampilkan kartu reksa dana kecuali nominal yang sedang diketik. Table chat membandingkan nilai ini
/// untuk mengukur ulang tinggi baris.
struct MutualFundState: Equatable {
    var stage = IntentCardStage.validating
    var catalog = MutualFundCatalog()
    /// Nil = langkah pilih produk.
    var review: MutualFundReview?
    /// Nil = belum di langkah pembelian.
    var purchase: MutualFundPurchase?
    /// Nil = form masih berjalan.
    var outcome: MutualFundOutcome?
    /// Pesan error di bawah titik PIN dari host; nil = tidak ada.
    var pinError: String?

    var step: MutualFundStep {
        if purchase != nil { return .purchase }
        return review == nil ? .chooseProduct : .productDetail
    }
}
