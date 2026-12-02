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
        let text = MutualFundFormat.change(MutualFundFixture.chart, currency: "IDR", locale: indonesian)
        #expect(text == "-12,09% (IDR -186,36)")
    }

    @Test
    func managedAssetsAreAbbreviated() {
        let text = MutualFundFormat.compactPrice(8_800_000_000_000, currency: "IDR", locale: indonesian)
        // Foundation memakai spasi tak terputus sebelum satuan, jadi "T" tidak terpisah dari angkanya.
        #expect(text == "IDR 8,8\u{00A0}T")
    }

    @Test
    func axisDateUsesTheFeatureLanguage() throws {
        let date = try #require(
            Calendar(identifier: .gregorian).date(from: DateComponents(year: 2026, month: 12, day: 1, hour: 12))
        )
        #expect(MutualFundFormat.axisDate(date, locale: indonesian) == "1 Des")
        #expect(MutualFundFormat.axisDate(date, locale: english) == "1 Dec")
    }
}
