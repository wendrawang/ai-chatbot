//
//  HTMLContentTests.swift
//  DesignKitTests
//
//  Created by Wendra on 4/12/26.
//

import SwiftUI
import Testing
import UIKit
import WebKit

@testable import DesignKit

/// Selama web view merender, area HTML menampilkan spinner (bukan kosong); setelah tinggi isi terbaca, spinner diganti
/// isi setinggi dokumen.
@MainActor
struct HTMLContentTests {
    @Test
    func loadingIsShownUntilTheDocumentIsRendered() async throws {
        let paragraphs = String(repeating: "<p>Syarat dan ketentuan yang panjang.</p>", count: 200)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 640))
        window.rootViewController = UIHostingController(
            rootView: ScrollView { HTMLContent(html: paragraphs, onOpenLink: { _ in }) }
        )
        window.makeKeyAndVisible()
        defer { window.isHidden = true }
        let root = try #require(window.rootViewController?.view)
        root.layoutIfNeeded()

        let webView = try #require(root.descendants(of: WKWebView.self).first)
        #expect(webView.bounds.height == .zero)
        #expect(!root.descendants(of: UIActivityIndicatorView.self).isEmpty)

        await waitUntil(timeout: 10) {
            root.layoutIfNeeded()
            return webView.bounds.height > .zero && root.descendants(of: UIActivityIndicatorView.self).isEmpty
        }
    }
}
