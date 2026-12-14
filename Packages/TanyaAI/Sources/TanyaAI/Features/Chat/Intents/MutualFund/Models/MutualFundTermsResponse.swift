//
//  MutualFundTermsResponse.swift
//  TanyaAI
//
//  Created by Wendra on 11/12/26.
//

/// Jawaban `MutualFundService.terms()`: `html` untuk ditampilkan di sheet syarat & ketentuan, `context` data host
/// yang dibawa ke pemeriksaan sebelum PIN setelah nasabah menyetujuinya.
public struct MutualFundTermsResponse {
    public let html: String
    public let context: any MutualFundTermsContext

    public init(html: String, context: any MutualFundTermsContext) {
        self.html = html
        self.context = context
    }
}
