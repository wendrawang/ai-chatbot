//
//  MutualFundUITests.swift
//  TanyaAISandboxUITests
//
//  Created by Wendra on 2/12/26.
//

import XCTest

/// `--mutual-fund-demo`: pesan bot membuka kartu reksa dana tiga langkah. Langkah 1: lima produk dulu lalu "Tampilkan
/// lebih banyak/sedikit", jenis dan mata uang lewat bottom sheet, peringatan risiko untuk saham, "Batalkan" mengakhiri
/// form. Langkah 2: informasi produk. Langkah 3: sumber dana, nominal, S&K di sheet ("Setuju" aktif setelah digulir
/// sampai bawah), toggle biaya bisa dimatikan, Konfirmasi membuka sheet konfirmasi, Konfirmasi di sheet itu membuka
/// PIN, lalu kartu hasil dengan "Lihat Bukti Transaksi". Validasi ditolak = kartu tidak tampil. PIN di sini PIN tiruan
/// sandbox.
final class MutualFundUITests: XCTestCase {
    private let application = XCUIApplication()

    override func setUp() {
        super.setUp()
        continueAfterFailure = false
    }

    func testCardListsFiveProductsThenShowsMoreAndLess() {
        let card = launchUntilTheCardLists()
        XCTAssertEqual(products.count, 5, "lima produk dulu")
        XCTAssertTrue(card.staticTexts["Mutual Fund Purchase"].exists)
        XCTAssertTrue(element("Step 1 of 3 · Choose product").exists)
        capture("mutual-fund-list")

        let toggle = application.buttons["chat.mutualFund.seeAll"]
        application.revealReferenceLetter(toggle)
        XCTAssertEqual(toggle.label, "Show more")
        toggle.tap()
        XCTAssertEqual(products.count, 6, "semua produk pasar uang IDR")
        application.revealReferenceLetter(toggle)
        XCTAssertEqual(toggle.label, "Show less")
        toggle.tap()
        XCTAssertEqual(products.count, 5)
    }

    func testTypeAndCurrencyNarrowTheListAndCancelEndsTheForm() {
        launchUntilTheCardLists()
        let category = application.buttons["chat.mutualFund.category"]
        let currency = application.buttons["chat.mutualFund.currency"]
        application.revealReferenceLetter(category)
        XCTAssertEqual(category.value as? String, "Pasar Uang", "nama jenis dari BE, tidak diterjemahkan")
        XCTAssertEqual(currency.value as? String, "IDR", "tanpa Semua: mata uang pertama terpilih")
        XCTAssertEqual(currency.frame.minY, category.frame.minY, accuracy: 1, "di samping jenis reksa dana")
        XCTAssertLessThan(currency.frame.width, category.frame.width, "mata uang lebih sempit")
        XCTAssertFalse(element("chat.mutualFund.riskWarning").exists)

        choose("Saham", from: category, sheetTitle: "Mutual fund type")
        XCTAssertTrue(element("chat.mutualFund.riskWarning").exists, "saham di atas profil risiko")
        XCTAssertEqual(products.count, 5, "lima produk saham dulu")
        choose("USD", from: currency, sheetTitle: "Currency")
        XCTAssertEqual(products.count, 4, "saham USD")
        XCTAssertFalse(application.buttons["chat.mutualFund.seeAll"].exists)
        capture("mutual-fund-risk-warning")

        tapCancel()
        XCTAssertTrue(element("chat.mutualFund.cancelled").waitForExistence(timeout: 3))
        XCTAssertFalse(products.firstMatch.exists)
    }

    func testPurchaseGoesFromProductInformationToTheReceipt() {
        launchUntilTheCardLists()
        openProductInformation()
        tapCancel()
        XCTAssertTrue(element("Step 1 of 3 · Choose product").waitForExistence(timeout: 3), "kembali satu langkah")
        openProductInformation()
        capture("mutual-fund-detail")
        tapConfirm()
        XCTAssertTrue(element("Step 3 of 3 · Purchase").waitForExistence(timeout: 5))

        let account = application.buttons["chat.mutualFund.account"]
        XCTAssertTrue(account.waitForExistence(timeout: 5))
        chooseAccount(from: account)
        acceptTerms()
        enterAmount("100000")
        switchFeeOff()
        capture("mutual-fund-purchase")

        tapConfirm()
        acceptConfirmation()
        XCTAssertTrue(application.buttons["pin.digit.1"].waitForExistence(timeout: 5), "PIN setelah validasi")
        capture("mutual-fund-pin")
        for digit in "123456" {
            application.buttons["pin.digit.\(digit)"].tap()
        }
        let receipt = application.buttons["chat.intent.receipt"]
        XCTAssertTrue(receipt.waitForExistence(timeout: 5))
        XCTAssertEqual(receipt.label, "View Transaction Receipt")
        XCTAssertTrue(waitUntilGone(element("sheet")))
        capture("mutual-fund-purchased")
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

    @discardableResult
    func launchUntilTheCardLists() -> XCUIElement {
        launchAndAskForMutualFunds()
        let card = element("chat.mutualFund.card")
        XCTAssertTrue(card.waitForExistence(timeout: 10))
        XCTAssertTrue(products.firstMatch.waitForExistence(timeout: 5))
        return card
    }

    func openProductInformation() {
        let product = products.firstMatch
        application.revealReferenceLetter(product)
        product.tap()
        XCTAssertTrue(element("Step 2 of 3 · Product details").waitForExistence(timeout: 5))
        XCTAssertTrue(element("chat.mutualFund.detail").waitForExistence(timeout: 5))
    }

    func chooseAccount(from field: XCUIElement) {
        application.revealReferenceLetter(field)
        field.tap()
        let sheet = element("sheet")
        XCTAssertTrue(sheet.waitForExistence(timeout: 3))
        let giro = sheet.buttons.matching(NSPredicate(format: "label BEGINSWITH %@", "Giro Nusa")).firstMatch
        XCTAssertTrue(giro.waitForExistence(timeout: 5), "daftar rekening dimuat saat sheet dibuka")
        capture("mutual-fund-accounts")
        giro.tap()
        XCTAssertTrue(waitUntilGone(sheet))
        XCTAssertEqual(field.value as? String, "Giro Nusa - 7781 2003 4551")
    }

    func acceptTerms() {
        let terms = application.buttons["chat.mutualFund.terms"]
        application.revealReferenceLetter(terms)
        terms.tap()
        let sheet = element("sheet")
        XCTAssertTrue(sheet.waitForExistence(timeout: 3))
        XCTAssertTrue(sheet.staticTexts["Terms & Conditions"].exists)
        let agree = sheet.buttons["Agree"]
        XCTAssertTrue(agree.waitForExistence(timeout: 3))
        XCTAssertFalse(agree.isEnabled, "Setuju belum aktif sebelum S&K digulir sampai bawah")
        sheet.swipeUp()
        sheet.swipeUp()
        XCTAssertTrue(waitUntil { agree.isEnabled }, "Setuju aktif setelah S&K digulir sampai bawah")
        capture("mutual-fund-terms")
        agree.tap()
        XCTAssertTrue(waitUntilGone(sheet))
    }

    func enterAmount(_ digits: String) {
        let amount = application.textFields.matching(identifier: "chat.mutualFund.amount").firstMatch
        application.revealReferenceLetter(amount)
        amount.tap()
        amount.typeText(digits)
        XCTAssertEqual(amount.value as? String, "IDR 100,000")
    }

    /// Toggle biaya nyala sejak awal dan bisa dimatikan nasabah.
    func switchFeeOff() {
        let fee = application.switches["chat.mutual.fund.fee.included"]
        application.revealReferenceLetter(fee)
        XCTAssertEqual(fee.value as? String, "1")
        fee.switches.firstMatch.tap()
        XCTAssertTrue(waitUntil { fee.value as? String == "0" }, "toggle biaya bisa dimatikan")
    }

    func tapCancel() {
        let cancel = application.buttons["chat.intent.cancel"]
        application.revealReferenceLetter(cancel)
        cancel.tap()
    }

    /// Sheet konfirmasi dari pemeriksaan host; Konfirmasi menutupnya lalu PIN terbuka setelah validasi.
    func acceptConfirmation() {
        let sheet = element("sheet")
        XCTAssertTrue(sheet.waitForExistence(timeout: 5), "konfirmasi setelah pemeriksaan")
        XCTAssertTrue(sheet.staticTexts["Purchase Confirmation"].exists)
        capture("mutual-fund-confirmation")
        sheet.buttons["confirmation.confirm"].tap()
    }

    func tapConfirm() {
        let confirm = application.buttons["chat.intent.confirm"]
        application.revealReferenceLetter(confirm)
        XCTAssertTrue(waitUntil { confirm.isEnabled })
        confirm.tap()
    }

    /// Ketuk field, pilih satu baris di bottom sheet, lalu tunggu sheet tertutup.
    func choose(_ option: String, from field: XCUIElement, sheetTitle: String) {
        application.revealReferenceLetter(field)
        field.tap()
        let sheet = element("sheet")
        XCTAssertTrue(sheet.waitForExistence(timeout: 3))
        XCTAssertTrue(sheet.staticTexts[sheetTitle].exists)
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

    func waitUntil(_ condition: () -> Bool) -> Bool {
        let deadline = Date().addingTimeInterval(5)
        while !condition(), Date() < deadline {
            RunLoop.current.run(until: Date().addingTimeInterval(0.1))
        }
        return condition()
    }

    func waitUntilGone(_ element: XCUIElement) -> Bool {
        waitUntil { !element.exists }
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
