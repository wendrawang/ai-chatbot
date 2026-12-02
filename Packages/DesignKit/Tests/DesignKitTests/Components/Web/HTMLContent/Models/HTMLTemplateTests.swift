//
//  HTMLTemplateTests.swift
//  DesignKitTests
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI
import Testing

@testable import DesignKit

/// Isi dari BE dibungkus dengan font Fira Sans dari bundle dan warna token; folder font tersedia sebagai base URL.
struct HTMLTemplateTests {
    @Test
    func documentWrapsTheBodyWithDesignFontAndColors() throws {
        let document = HTMLTemplate.document(
            body: "<p>Syarat</p>",
            fontSize: 14,
            textColor: Color(red: 1, green: 0, blue: 0),
            linkColor: Color(red: 0, green: 0, blue: 1)
        )
        #expect(document.contains("<body><p>Syarat</p></body>"))
        #expect(document.contains("FiraSans-Regular.ttf"))
        #expect(document.contains("color: #FF0000"))
        #expect(document.contains("a { color: #0000FF; }"))
        let directory = try #require(HTMLTemplate.fontDirectory)
        #expect(FileManager.default.fileExists(atPath: directory.appendingPathComponent("FiraSans-Regular.ttf").path))
    }
}
