//
//  MutualFundCategory+Copy.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

extension MutualFundCategory {
    /// Teks pilihan jenis reksa dana.
    var title: ChatCopy {
        switch self {
        case .moneyMarket:
            return .mutualFundMoneyMarket
        case .fixedIncome:
            return .mutualFundFixedIncome
        case .balanced:
            return .mutualFundBalanced
        case .equity:
            return .mutualFundEquity
        }
    }
}
