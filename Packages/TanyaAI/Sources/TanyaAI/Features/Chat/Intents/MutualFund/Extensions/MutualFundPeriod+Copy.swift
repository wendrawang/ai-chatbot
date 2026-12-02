//
//  MutualFundPeriod+Copy.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

extension MutualFundPeriod {
    /// Teks chip periode.
    var title: ChatCopy {
        switch self {
        case .oneDay:
            return .mutualFundOneDay
        case .oneWeek:
            return .mutualFundOneWeek
        case .oneMonth:
            return .mutualFundOneMonth
        case .threeMonths:
            return .mutualFundThreeMonths
        case .oneYear:
            return .mutualFundOneYear
        }
    }
}
