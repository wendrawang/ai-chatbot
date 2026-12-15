//
//  MutualFundDocumentTests.swift
//  TanyaAITests
//
//  Created by Wendra on 15/12/26.
//

import Foundation
import Testing

@testable import TanyaAI

/// Nama salinan lokal = judul dokumen (judul QuickLook) dengan ekstensi yang dikenali QuickLook.
struct MutualFundDocumentTests {
    @Test
    func fileNameKeepsTheExtensionOfTheURL() {
        let document = MutualFundDocument(
            id: "fact", title: "Fund Fact Sheet", url: URL(string: "https://x.test/a.PNG")!)
        #expect(document.fileName == "Fund Fact Sheet.PNG")
    }

    @Test
    func urlWithoutExtensionIsSavedAsPDF() {
        let document = MutualFundDocument(id: "doc", title: "Prospektus", url: URL(string: "https://x.test/doc?id=1")!)
        #expect(document.fileName == "Prospektus.pdf")
    }

    @Test
    func slashesInTheTitleDoNotBecomeFolders() {
        let document = MutualFundDocument(
            id: "doc", title: "Ringkasan 1/2: Risiko", url: URL(string: "https://x.test/a.pdf")!)
        #expect(document.fileName == "Ringkasan 1-2- Risiko.pdf")
    }

    @Test
    func emptyTitleFallsBackToTheID() {
        let document = MutualFundDocument(id: "prospectus", title: "", url: URL(string: "https://x.test/a.pdf")!)
        #expect(document.fileName == "prospectus.pdf")
    }
}
