//
//  MutualFundAllocationColors.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import DesignKit
import Foundation
import SwiftUI

/// Alokasi aset ke bagian `ProportionBar`: warna hex dari BE bila ada, selain itu warna bawaan bergiliran sesuai urutan
/// (merah tua, merah, biru tua seperti sketch).
/// TODO: Konfirmasi warna bawaan dengan Figma; sementara token yang paling dekat dengan sketch.
@MainActor
enum MutualFundAllocationColors {
    static func segments(
        _ allocations: [MutualFundAllocation],
        colors: any FigmaColorProtocol,
        locale: Locale
    ) -> [ProportionSegment] {
        let palette = [colors.colorsTextBrand, colors.colorsTextPrimaryDark, colors.colorsTextSecondary]
        return allocations.enumerated().map { index, allocation in
            let fallback = palette[index % palette.count]
            return ProportionSegment(
                id: allocation.label,
                label: allocation.label,
                valueText: MutualFundFormat.percent(allocation.percent, locale: locale),
                weight: NSDecimalNumber(decimal: allocation.percent).doubleValue,
                color: allocation.color.map { Color(hex: $0, fallback: fallback) } ?? fallback
            )
        }
    }
}
