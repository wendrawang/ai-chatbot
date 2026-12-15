//
//  MutualFundDocumentKey.swift
//  TanyaAI
//
//  Created by Wendra on 15/12/26.
//

/// Kunci salinan dokumen yang sudah diunduh. `id` dokumen bisa sama di produk lain (mis. "prospectus") dengan isi
/// berbeda, jadi produknya ikut menjadi kunci.
struct MutualFundDocumentKey: Hashable {
    let productID: String
    let documentID: String
}
