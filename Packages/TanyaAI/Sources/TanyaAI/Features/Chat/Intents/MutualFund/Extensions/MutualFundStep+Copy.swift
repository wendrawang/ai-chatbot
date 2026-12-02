//
//  MutualFundStep+Copy.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

extension MutualFundStep {
    /// Nama langkah di kepala kartu.
    var title: ChatCopy {
        switch self {
        case .chooseProduct:
            return .mutualFundStepChoose
        case .productDetail:
            return .mutualFundStepDetail
        case .purchase:
            return .mutualFundStepPurchase
        }
    }
}
