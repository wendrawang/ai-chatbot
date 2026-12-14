//
//  MutualFundAccountResponse.swift
//  TanyaAI
//
//  Created by Wendra on 11/12/26.
//

/// Satu rekening dari jawaban `MutualFundService.accounts(currencyCode:)`: `account` untuk ditampilkan di sheet sumber
/// dana, `context` data host yang dibawa ke pemeriksaan sebelum PIN bila rekening ini dipilih. Keduanya dipisah supaya
/// `account` tetap bisa dibandingkan oleh state kartu.
public struct MutualFundAccountResponse {
    public let account: MutualFundAccount
    public let context: any MutualFundAccountContext

    public init(account: MutualFundAccount, context: any MutualFundAccountContext) {
        self.account = account
        self.context = context
    }
}
