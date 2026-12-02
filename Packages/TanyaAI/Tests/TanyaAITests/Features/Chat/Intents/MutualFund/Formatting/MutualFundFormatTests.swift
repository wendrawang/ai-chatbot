//
//  MutualFundFormatTests.swift
//  TanyaAITests
//
//  Created by Wendra on 2/12/26.
//

import Foundation
import Testing

@testable import TanyaAI

/// Format mengikuti bahasa fitur: pemisah ribuan/desimal Indonesia, tanda +/− selalu tampil pada perubahan.
@MainActor
struct MutualFundFormatTests {
    private let indonesian = Locale(identifier: "id_ID")
    private let english = Locale(identifier: "en_US")

    @Test
    func priceKeepsTwoDecimalsAfterTheCurrencyCode() {
        #expect(MutualFundFormat.price(1_370.52, currency: "IDR", locale: indonesian) == "IDR 1.370,52")
        #expect(MutualFundFormat.price(1_370.5, currency: "USD", locale: english) == "USD 1,370.50")
    }

    @Test
    func percentAlwaysShowsItsSign() {
        #expect(MutualFundFormat.signedPercent(4.06, locale: indonesian) == "+4,06%")
        #expect(MutualFundFormat.signedPercent(-0.5, locale: indonesian) == "-0,50%")
    }

    @Test
    func changeCombinesPercentAndAmount() {
        let text = MutualFundFormat.change(-186.36, percent: -12.09, currency: "IDR", locale: indonesian)
        #expect(text == "-12,09% (IDR -186,36)")
    }

    @Test
    func metricKeepsTheBackendLabelWithAnArrow() {
        let rising = MutualFundFormat.metric(MutualFundMetric(label: "YTM", percent: 7.17), locale: indonesian)
        let falling = MutualFundFormat.metric(MutualFundMetric(label: "Return 1Y", percent: -0.5), locale: indonesian)
        #expect(rising == "YTM ↗\u{FE0E} 7,17%")
        #expect(falling == "Return 1Y ↘\u{FE0E} 0,50%")
    }

    @Test
    func managedAssetsAreAbbreviated() {
        let text = MutualFundFormat.compactPrice(8_800_000_000_000, currency: "IDR", locale: indonesian)
        // Foundation memakai spasi tak terputus sebelum satuan, jadi "T" tidak terpisah dari angkanya.
        #expect(text == "IDR 8,8\u{00A0}T")
    }
}
