//
//  MutualFundState.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

/// Semua yang ditampilkan kartu reksa dana. Table chat membandingkan nilai ini untuk mengukur ulang tinggi baris.
struct MutualFundState: Equatable {
    var stage = IntentCardStage.validating
    var riskProfile = MutualFundLoad<MutualFundRiskProfile>.loading
    var catalog = MutualFundCatalog()
    /// Nil = langkah pilih produk.
    var review: MutualFundReview?

    var step: MutualFundStep {
        review == nil ? .chooseProduct : .productDetail
    }
}
