//
//  MutualFundDocumentDownloadTests.swift
//  TanyaAITests
//
//  Created by Wendra on 15/12/26.
//

import Foundation
import Testing

@testable import TanyaAI

/// Dokumen produk diunduh host, disimpan sekali per produk di folder halaman, lalu dibuka di QuickLook. Satu unduhan
/// pada satu waktu; gagal = error host.
@MainActor
struct MutualFundDocumentDownloadTests {
    @Test
    func downloadedDocumentIsSavedUnderItsTitleInsideThePageFolder() async throws {
        let fixture = try await MutualFundDocumentFixture.review()
        let file = try #require(await fixture.flow.openDocument(MutualFundFixture.prospectus))

        #expect(file.lastPathComponent == "Prospektus.pdf")
        #expect(file.path.hasPrefix(fixture.folder.path))
        #expect(try Data(contentsOf: file) == MutualFundFixture.documentData)
        #expect(fixture.flow.downloadingDocumentID == nil)
    }

    @Test
    func openingTheSameDocumentAgainUsesTheSavedCopy() async throws {
        let fixture = try await MutualFundDocumentFixture.review()
        let first = await fixture.flow.openDocument(MutualFundFixture.prospectus)
        let second = await fixture.flow.openDocument(MutualFundFixture.prospectus)

        #expect(first != nil)
        #expect(second == first)
        #expect(fixture.service.downloadedDocuments.count == 1)
    }

    @Test
    func documentWithTheSameIDFromAnotherProductIsDownloadedAgain() async throws {
        let fixture = try await MutualFundDocumentFixture.review()
        let first = await fixture.flow.openDocument(MutualFundFixture.prospectus)
        fixture.flow.backToCatalog()
        try await MutualFundFlowFixture.openReview(on: fixture.flow, product: MutualFundFixture.products[1])
        let second = await fixture.flow.openDocument(MutualFundFixture.prospectus)

        #expect(first != nil)
        #expect(second != nil)
        #expect(second != first)
        #expect(fixture.service.downloadedDocuments.count == 2)
    }

    @Test
    func anotherDocumentWaitsUntilTheDownloadFinishes() async throws {
        let fixture = try await MutualFundDocumentFixture.review()
        let factSheet = MutualFundDocument(
            id: "fact-sheet",
            title: "Fund Fact Sheet",
            url: URL(fileURLWithPath: "/fixture/fact-sheet.pdf")
        )
        var downloading: String?
        var concurrent: URL?
        fixture.service.beforeDownload = {
            downloading = fixture.flow.downloadingDocumentID
            fixture.service.beforeDownload = nil
            concurrent = await fixture.flow.openDocument(factSheet)
        }
        let file = await fixture.flow.openDocument(MutualFundFixture.prospectus)

        #expect(downloading == MutualFundFixture.prospectus.id)
        #expect(concurrent == nil)
        #expect(file != nil)
        #expect(fixture.service.downloadedDocuments == [MutualFundFixture.prospectus])
    }

    @Test
    func failedDownloadIsShownByTheHostAndCanBeRetried() async throws {
        let fixture = try await MutualFundDocumentFixture.review()
        fixture.service.downloadResult = .failure(URLError(.timedOut))
        let failed = await fixture.flow.openDocument(MutualFundFixture.prospectus)

        #expect(failed == nil)
        #expect(fixture.service.presentedErrorCount == 1)
        #expect(fixture.flow.downloadingDocumentID == nil)

        fixture.service.downloadResult = .success(MutualFundFixture.documentData)
        #expect(await fixture.flow.openDocument(MutualFundFixture.prospectus) != nil)
        #expect(fixture.service.downloadedDocuments.count == 2)
    }
}
