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
    func percentKeepsTwoDecimals() {
        #expect(MutualFundFormat.percent(94.89, locale: indonesian) == "94,89%")
        #expect(MutualFundFormat.percent(0, locale: english) == "0.00%")
    }

    @Test
    func initialsTakeTheFirstTwoWords() {
        #expect(MutualFundFormat.initials(of: "dana kas nusa") == "DK")
        #expect(MutualFundFormat.initials(of: "Saham") == "S")
    }

    @Test
    func metricKeepsTheBackendLabelWithAnArrow() {
        let rising = MutualFundFormat.metric(MutualFundMetric(label: "YTM", percent: 7.17), locale: indonesian)
        let falling = MutualFundFormat.metric(MutualFundMetric(label: "Return 1Y", percent: -0.5), locale: indonesian)
        #expect(rising == "YTM ↗\u{FE0E} 7,17%")
        #expect(falling == "Return 1Y ↘\u{FE0E} 0,50%")
    }

    /// Nilai `Double` dari BE tampil tanpa sisa biner: 0,1 + 0,2 tetap "0,30".
    @Test
    func doubleValuesFromTheBackendAreRounded() {
        #expect(MutualFundFormat.price(0.1 + 0.2, currency: "USD", locale: english) == "USD 0.30")
        #expect(MutualFundFormat.percent(33.333_333, locale: indonesian) == "33,33%")
    }
}
