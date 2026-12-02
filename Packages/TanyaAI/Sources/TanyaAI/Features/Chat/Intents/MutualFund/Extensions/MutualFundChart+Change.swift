//
//  MutualFundChart+Change.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Perubahan NAB selama periode, dari titik pertama ke terakhir respons chart. Nil bila titik kurang dari dua.
extension MutualFundChart {
    var change: Decimal? {
        guard let first = points.first, let last = points.last, points.count > MutualFundRules.minimumChangePoints
        else { return nil }
        return last.value - first.value
    }

    /// Dalam persen terhadap titik pertama, mis. 3,64. Nil bila titik pertama nol.
    var changePercent: Decimal? {
        guard let change, let first = points.first?.value, first != .zero else { return nil }
        return change / first * MutualFundRules.percentScale
    }
}
