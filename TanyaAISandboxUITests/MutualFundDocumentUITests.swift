//
//  MutualFundDocumentUITests.swift
//  TanyaAISandboxUITests
//
//  Created by Wendra on 15/12/26.
//

import XCTest

/// `--mutual-fund-demo`: dokumen produk di langkah informasi produk diunduh host tiruan (PDF berisi judulnya, jeda 2
/// detik). Selama unduhan, ikon tombol yang diketuk menjadi spinner dan tombol dokumen lain nonaktif; selesai =
/// QuickLook halaman. `--mutual-fund-document-failure` = unduhan gagal: error host tampil dan tombol aktif lagi.
final class MutualFundDocumentUITests: XCTestCase {
    private let application = XCUIApplication()

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    func testDocumentShowsASpinnerWhileDownloadingThenOpensInQuickLook() {
        openProductInformation()
        let prospectus = application.buttons["Prospektus"]
        application.revealReferenceLetter(prospectus)
        prospectus.tap()

        XCTAssertTrue(spinner.waitForExistence(timeout: 2))
        XCTAssertFalse(application.buttons["Fund Fact Sheet"].isEnabled, "satu unduhan pada satu waktu")
        XCTAssertTrue(prospectus.isEnabled, "tombol yang mengunduh tidak diredupkan, jadi spinner tetap jelas")
        XCTAssertTrue(waitUntilGone(spinner, timeout: 10))
        XCTAssertFalse(element("chat.mutualFund.detail").isHittable, "QuickLook menutupi halaman chat")
    }

    func testFailedDownloadShowsTheHostErrorAndEnablesTheDocumentsAgain() {
        openProductInformation(extraArguments: ["--mutual-fund-document-failure"])
        let prospectus = application.buttons["Prospektus"]
        application.revealReferenceLetter(prospectus)
        prospectus.tap()

        XCTAssertTrue(spinner.waitForExistence(timeout: 2))
        let hostError = application.staticTexts["The host could not submit your reference letter."]
        XCTAssertTrue(hostError.waitForExistence(timeout: 10))
        XCTAssertFalse(spinner.exists)
        XCTAssertTrue(application.buttons["Fund Fact Sheet"].isEnabled)
    }
}

// MARK: - Helpers

private extension MutualFundDocumentUITests {
    var spinner: XCUIElement { element("icon.text.button.loading") }

    func openProductInformation(extraArguments: [String] = []) {
        application.launchArguments = ["--language", "en", "--mutual-fund-demo"] + extraArguments
        application.launch()
        let entry = application.buttons["sandbox.open"]
        XCTAssertTrue(entry.waitForExistence(timeout: 10))
        entry.tap()
        let input = application.textViews["composer.input"]
        XCTAssertTrue(input.waitForExistence(timeout: 10))
        input.tap()
        input.typeText("Beli reksa dana")
        application.buttons["composer.send"].tap()
        let product = application.buttons.matching(identifier: "chat.mutualFund.product").firstMatch
        XCTAssertTrue(product.waitForExistence(timeout: 10))
        application.revealReferenceLetter(product)
        product.tap()
        XCTAssertTrue(element("chat.mutualFund.detail").waitForExistence(timeout: 5))
    }

    func waitUntilGone(_ element: XCUIElement, timeout: TimeInterval) -> Bool {
        let gone = expectation(for: NSPredicate(format: "exists == false"), evaluatedWith: element)
        return XCTWaiter.wait(for: [gone], timeout: timeout) == .completed
    }

    func element(_ identifier: String) -> XCUIElement {
        application.descendants(matching: .any)[identifier].firstMatch
    }
}
