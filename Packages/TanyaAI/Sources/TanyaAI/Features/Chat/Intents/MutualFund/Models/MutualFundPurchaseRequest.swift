//
//  MutualFundPurchaseRequest.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Isi pembelian yang diperiksa host sebelum PIN dan dikirim bersama PIN.
public struct MutualFundPurchaseRequest: Equatable, Sendable {
    public let productID: String
    public let accountID: String
    /// Nominal pembelian dalam mata uang produk.
    public let amount: Decimal
    public let currency: String

    public init(productID: String, accountID: String, amount: Decimal, currency: String) {
        self.productID = productID
        self.accountID = accountID
        self.amount = amount
        self.currency = currency
    }
}
