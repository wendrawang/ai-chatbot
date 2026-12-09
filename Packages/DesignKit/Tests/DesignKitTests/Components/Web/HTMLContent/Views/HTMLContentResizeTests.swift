//
//  HTMLContentResizeTests.swift
//  DesignKitTests
//
//  Created by Wendra on 9/12/26.
//

import SwiftUI
import Testing
import UIKit
import WebKit

@testable import DesignKit

/// Lebar wadah berubah (rotasi, layout adaptif): teks membungkus ulang, jadi tinggi web view diukur ulang. Lebih
/// sempit = lebih tinggi, supaya ujung dokumen tidak terpotong; kembali lebar = tinggi kembali, tanpa ruang kosong.
@MainActor
@Suite(.serialized)
struct HTMLContentResizeTests {
    private let wideWidth: CGFloat = 390
    private let narrowWidth: CGFloat = 320

    /// Juga untuk HTML BE yang memasang tinggi penuh pada `html` dan `body`: tingginya ikut frame lama, jadi yang
    /// dihitung tetap batas bawah isi.
    @Test(arguments: [String(), "<style>html, body { height: 100%; }</style>"])
    func widthChangeRemeasuresTheDocument(style: String) async throws {
        let sentence = String(repeating: "Syarat dan ketentuan yang panjang sekali untuk dibungkus. ", count: 6)
        let paragraphs = style + String(repeating: "<p>\(sentence)</p>", count: 20)
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: wideWidth, height: 640))
        window.rootViewController = UIHostingController(
            rootView: ScrollView { HTMLContent(html: paragraphs, onOpenLink: { _ in }) }
        )
        window.makeKeyAndVisible()
        defer { window.isHidden = true }
        let root = try #require(window.rootViewController?.view)
        root.layoutIfNeeded()
        let webView = try #require(root.descendants(of: WKWebView.self).first)
        await waitUntil(timeout: 10) {
            root.layoutIfNeeded()
            return webView.bounds.height > .zero
        }
        let wideHeight = webView.bounds.height

        resize(window, to: narrowWidth)
        await waitUntil(timeout: 5) {
            root.layoutIfNeeded()
            return webView.bounds.height > wideHeight
        }
        let narrowHeight = webView.bounds.height
        #expect(await documentHeight(of: webView) == narrowHeight, "seluruh dokumen masuk frame")

        resize(window, to: wideWidth)
        await waitUntil(timeout: 5) {
            root.layoutIfNeeded()
            return webView.bounds.height == wideHeight
        }
    }
}

// MARK: - Helpers

private extension HTMLContentResizeTests {
    func resize(_ window: UIWindow, to width: CGFloat) {
        window.frame.size.width = width
        window.layoutIfNeeded()
    }

    /// Tinggi isi dokumen menurut WebKit, dibaca dengan skrip yang sama dengan komponen.
    func documentHeight(of webView: WKWebView) async -> CGFloat? {
        try? await webView.evaluateJavaScript(HTMLTemplate.heightScript) as? CGFloat
    }
}
