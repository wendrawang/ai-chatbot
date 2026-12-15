//
//  FileManagerMutualFundDocumentTests.swift
//  TanyaAITests
//
//  Created by Wendra on 15/12/26.
//

import Foundation
import Testing

@testable import TanyaAI

/// Tiap dokumen mendapat folder unik di dalam folder halaman, jadi nama sama tidak saling menimpa.
struct FileManagerMutualFundDocumentTests {
    @Test
    func documentsWithTheSameNameDoNotOverwriteEachOther() throws {
        let folder = FileManager.default.temporaryDirectory.appendingPathComponent(UUID().uuidString)
        defer { try? FileManager.default.removeItem(at: folder) }
        let first = try FileManager.default.saveMutualFundDocument(
            Data("a".utf8), named: "Prospektus.pdf", into: folder)
        let second = try FileManager.default.saveMutualFundDocument(
            Data("b".utf8), named: "Prospektus.pdf", into: folder)

        #expect(first != second)
        #expect(
            first.deletingLastPathComponent().deletingLastPathComponent().standardizedFileURL
                == folder.standardizedFileURL)
        #expect(try Data(contentsOf: first) == Data("a".utf8))
        #expect(try Data(contentsOf: second) == Data("b".utf8))
    }
}
