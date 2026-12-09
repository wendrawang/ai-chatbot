//
//  MutualFundDetailResponse.swift
//  TanyaAI
//
//  Created by Wendra on 9/12/26.
//

/// Jawaban host untuk detail produk: `detail` untuk ditampilkan, `context` data host yang dibawa ke pemeriksaan
/// sebelum PIN. Keduanya dipisah supaya `detail` tetap bisa dibandingkan oleh state kartu.
public struct MutualFundDetailResponse {
    public let detail: MutualFundDetail
    public let context: any MutualFundDetailContext

    public init(detail: MutualFundDetail, context: any MutualFundDetailContext) {
        self.detail = detail
        self.context = context
    }
}
