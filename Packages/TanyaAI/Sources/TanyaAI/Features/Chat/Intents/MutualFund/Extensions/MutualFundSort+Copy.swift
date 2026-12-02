//
//  MutualFundSort+Copy.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

extension MutualFundSort {
    /// Teks pilihan urutan di panel "Urutkan dan filter".
    var title: ChatCopy {
        switch self {
        case .name:
            return .mutualFundSortName
        case .annualReturn:
            return .mutualFundSortReturn
        case .netAssetValue:
            return .mutualFundSortPrice
        case .managedAssets:
            return .mutualFundSortAssets
        }
    }
}
