//
//  MutualFundUITests.swift
//  TanyaAISandboxUITests
//
//  Created by Wendra on 2/12/26.
//

import XCTest

/// `--mutual-fund-demo`: pesan bot membuka kartu reksa dana. Lima produk dulu lalu "Lihat semua", panel urut/filter
/// terbuka di dalam kartu, jenis reksa dana dan mata uang dipilih lewat bottom sheet, memilih produk berganti ke
/// langkah detail dengan grafik, "Lanjut" menampilkan teks segera hadir, dan "Ganti produk" kembali ke daftar.
/// Validasi ditolak = kartu tidak tampil.
final class MutualFundUITests: XCTestCase {
    private let application = XCUIApplication()

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    func testCardListsFiveProductsThenAllAndOpensTheFilter() {
        let card = launchUntilTheCardLists()
        XCTAssertEqual(products.count, 5, "lima produk dulu")
        XCTAssertTrue(card.staticTexts["Step 1 · Choose product"].exists)
        XCTAssertTrue(element("chat.mutualFund.riskProfile").waitForExistence(timeout: 5))
        capture("mutual-fund-list")

        let seeAll = application.buttons["chat.mutualFund.seeAll"]
        application.revealReferenceLetter(seeAll)
        seeAll.tap()
        XCTAssertEqual(products.count, 7, "semua produk pasar uang")
        XCTAssertFalse(seeAll.exists)

        let filter = application.buttons["chat.mutualFund.filterToggle"]
        application.revealReferenceLetter(filter)
        filter.tap()
        XCTAssertTrue(card.staticTexts["Investment manager"].waitForExistence(timeout: 3))
        XCTAssertFalse(card.buttons["USD"].exists, "mata uang pindah ke field di samping jenis")
        capture("mutual-fund-filter")
        filter.tap()
        XCTAssertFalse(card.staticTexts["Investment manager"].exists)
    }

    func testTypeAndCurrencyNarrowTheListAndSurviveTheDetailStep() {
        let card = launchUntilTheCardLists()
        let category = application.buttons["chat.mutualFund.category"]
        let currency = application.buttons["chat.mutualFund.currency"]
        application.revealReferenceLetter(category)
        XCTAssertEqual(category.value as? String, "Money Market")
        XCTAssertEqual(currency.value as? String, "All")
        XCTAssertEqual(currency.frame.minY, category.frame.minY, accuracy: 1, "di samping jenis reksa dana")

        choose("Equity", from: category, sheetTitle: "Mutual fund type")
        XCTAssertEqual(products.count, 5, "lima produk saham dulu")
        XCTAssertTrue(application.buttons["See all (21)"].exists)
        choose("USD", from: currency, sheetTitle: "Currency")
        XCTAssertEqual(products.count, 4, "saham USD")
        XCTAssertFalse(application.buttons["chat.mutualFund.seeAll"].exists)

        let product = products.firstMatch
        application.revealReferenceLetter(product)
        product.tap()
        XCTAssertTrue(card.staticTexts["Step 2 · Product details"].waitForExistence(timeout: 5))
        XCTAssertTrue(element("chat.mutualFund.chart").waitForExistence(timeout: 5))
        capture("mutual-fund-detail")
        let continueButton = application.buttons["chat.mutualFund.continue"]
        application.revealReferenceLetter(continueButton)
        continueButton.tap()
        XCTAssertTrue(element("chat.mutualFund.comingSoon").waitForExistence(timeout: 3))

        let change = application.buttons["chat.mutualFund.changeProduct"]
        application.revealReferenceLetter(change)
        change.tap()
        XCTAssertTrue(card.staticTexts["Step 1 · Choose product"].waitForExistence(timeout: 3))
        XCTAssertEqual(products.count, 4, "daftar kembali ke saham USD")
        XCTAssertEqual(category.value as? String, "Equity")
        XCTAssertEqual(currency.value as? String, "USD")
    }

    func testRejectedValidationShowsNoCard() {
        launchAndAskForMutualFunds(extraArguments: ["--mutual-fund-invalid"])
        let loading = element("chat.mutualFund.loading")
        XCTAssertTrue(loading.waitForExistence(timeout: 10))
        XCTAssertTrue(waitUntilGone(loading))
        XCTAssertFalse(element("chat.mutualFund.card").exists)
    }
}

// MARK: - Helpers

private extension MutualFundUITests {
    var products: XCUIElementQuery {
        application.buttons.matching(identifier: "chat.mutualFund.product")
    }

    func launchUntilTheCardLists() -> XCUIElement {
        launchAndAskForMutualFunds()
        let card = element("chat.mutualFund.card")
        XCTAssertTrue(card.waitForExistence(timeout: 10))
        XCTAssertTrue(products.firstMatch.waitForExistence(timeout: 5))
        return card
    }

    /// Ketuk field, pilih satu baris di bottom sheet, lalu tunggu sheet tertutup.
    func choose(_ option: String, from field: XCUIElement, sheetTitle: String) {
        application.revealReferenceLetter(field)
        field.tap()
        let sheet = element("sheet")
        XCTAssertTrue(sheet.waitForExistence(timeout: 3))
        XCTAssertTrue(sheet.staticTexts[sheetTitle].exists)
        capture("mutual-fund-\(sheetTitle)")
        sheet.buttons[option].tap()
        XCTAssertTrue(waitUntilGone(sheet))
        XCTAssertEqual(field.value as? String, option)
    }

    func launchAndAskForMutualFunds(extraArguments: [String] = []) {
        application.launchArguments = ["--language", "en", "--mutual-fund-demo", "--with-history"] + extraArguments
        application.launch()
        let entry = application.buttons["sandbox.open"]
        XCTAssertTrue(entry.waitForExistence(timeout: 10))
        entry.tap()
        let input = application.textViews["composer.input"]
        XCTAssertTrue(input.waitForExistence(timeout: 10))
        input.tap()
        input.typeText("Beli reksa dana")
        application.buttons["composer.send"].tap()
    }

    func waitUntilGone(_ element: XCUIElement) -> Bool {
        let deadline = Date().addingTimeInterval(5)
        while element.exists, Date() < deadline {
            RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        }
        return !element.exists
    }

    func element(_ identifier: String) -> XCUIElement {
        application.descendants(matching: .any)[identifier].firstMatch
    }

    func capture(_ name: String) {
        let attachment = XCTAttachment(screenshot: application.screenshot())
        attachment.name = name
        attachment.lifetime = .keepAlways
        add(attachment)
    }
}
