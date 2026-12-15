//
//  MutualFundDocumentLifetimeTests.swift
//  TanyaAITests
//
//  Created by Wendra on 15/12/26.
//

import Foundation
import Testing

@testable import TanyaAI

/// Unduhan dokumen yang selesai setelah nasabah meninggalkan langkah informasi produk, kartunya dibuang, atau
/// halamannya ditutup tidak membuka QuickLook, tidak menampilkan error, dan tidak meninggalkan salinan.
@MainActor
struct MutualFundDocumentLifetimeTests {
    @Test
    func backToTheCatalogIgnoresTheDownloadAndFreesTheButtons() async throws {
        let fixture = try await MutualFundDocumentFixture.review()
        fixture.service.beforeDownload = { fixture.flow.backToCatalog() }
        let file = await fixture.flow.openDocument(MutualFundFixture.prospectus)

        #expect(file == nil)
        #expect(fixture.flow.downloadingDocumentID == nil)
        #expect(fixture.flow.documentRequestID == nil)
    }

    @Test
    func failedDownloadAfterConfirmingShowsNoError() async throws {
        let fixture = try await MutualFundDocumentFixture.review()
        fixture.service.downloadResult = .failure(URLError(.timedOut))
        fixture.service.beforeDownload = { fixture.flow.confirmProduct() }
        let file = await fixture.flow.openDocument(MutualFundFixture.prospectus)

        #expect(file == nil)
        #expect(fixture.flow.state.purchase != nil)
        #expect(fixture.service.presentedErrorCount == 0)
    }

    @Test
    func reopeningTheProductDuringADownloadStartsAFreshOne() async throws {
        let fixture = try await MutualFundDocumentFixture.review()
        let product = try #require(MutualFundFixture.products.first)
        var reopened: URL?
        fixture.service.beforeDownload = {
            fixture.service.beforeDownload = nil
            fixture.flow.backToCatalog()
            fixture.flow.choose(product)
            reopened = await fixture.flow.openDocument(MutualFundFixture.prospectus)
        }
        let stale = await fixture.flow.openDocument(MutualFundFixture.prospectus)

        #expect(reopened != nil)
        #expect(stale == nil)
        #expect(fixture.service.downloadedDocuments.count == 2)
    }

    @Test
    func discardedCardIgnoresALateDownload() async throws {
        let fixture = try await MutualFundDocumentFixture.review()
        fixture.service.beforeDownload = { fixture.flow.detach() }
        let file = await fixture.flow.openDocument(MutualFundFixture.prospectus)

        #expect(file == nil)
        #expect(fixture.service.presentedErrorCount == 0)
    }

    @Test
    func downloadFinishingAfterThePageClosedIsNotWritten() async throws {
        var isPageOpen = true
        let fixture = try await MutualFundDocumentFixture.review { isPageOpen }
        fixture.service.beforeDownload = { isPageOpen = false }
        let file = await fixture.flow.openDocument(MutualFundFixture.prospectus)

        #expect(file == nil)
        #expect(fixture.service.presentedErrorCount == 0)
        #expect(!FileManager.default.fileExists(atPath: fixture.folder.path))
    }

    /// Folder halaman diminta tiga kali: sebelum mengunduh, setelah mengunduh, dan setelah menulis. Halaman yang
    /// tertutup tepat saat salinan ditulis = folder yang dibuat ulang oleh penulisan dihapus lagi.
    @Test
    func pageClosedWhileSavingRemovesTheRecreatedFolder() async throws {
        var openAnswers = 0
        let fixture = try await MutualFundDocumentFixture.review {
            openAnswers += 1
            return openAnswers <= 2
        }
        let file = await fixture.flow.openDocument(MutualFundFixture.prospectus)

        #expect(file == nil)
        await waitUntil { !FileManager.default.fileExists(atPath: fixture.folder.path) }
    }
}
