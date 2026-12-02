//
//  MutualFundReview.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

/// Langkah informasi produk. Nama produk memakai data dari daftar, jadi langsung tampil selama detail diambil.
struct MutualFundReview: Equatable {
    let product: MutualFundProduct
    var detail = MutualFundLoad<MutualFundDetail>.loading
}
