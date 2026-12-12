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
/// isi setinggi dokumen. Di `BottomSheet`, `onReadToEnd` baru terpanggil setelah ujung dokumen terlihat. Berurutan
/// karena memakai window.
@MainActor
@Suite(.serialized)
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

    /// Dokumen lebih panjang dari sheet: tergambar saja belum dibaca; baru terbaca setelah sheet digulir sampai bawah.
    @Test
    func longDocumentIsReadOnlyAfterScrollingToTheEnd() async throws {
        var readCount = 0
        let window = showSheet(paragraphs: 200) { readCount += 1 }
        defer { window.isHidden = true }
        let webView = try #require(window.descendants(of: WKWebView.self).first)
        await waitUntil(timeout: 10) { webView.bounds.height > .zero }
        let sheetScroll = try #require(window.scrollViews.first { !($0.superview is WKWebView) })
        await waitUntil { sheetScroll.isScrollEnabled }
        try await Task.sleep(nanoseconds: 300_000_000)
        #expect(readCount == .zero)

        let bottom =
            sheetScroll.contentSize.height - sheetScroll.bounds.height + sheetScroll.adjustedContentInset.bottom
        sheetScroll.setContentOffset(CGPoint(x: .zero, y: bottom), animated: false)
        await waitUntil { readCount > .zero }
    }

    /// Dokumen yang muat di sheet langsung terbaca begitu tergambar.
    @Test
    func shortDocumentIsReadOnceRendered() async {
        var readCount = 0
        let window = showSheet(paragraphs: 1) { readCount += 1 }
        defer { window.isHidden = true }
        await waitUntil(timeout: 10) { readCount > .zero }
    }

    /// HTML BE yang memasang tinggi penuh pada `html` dan `body` tetap tergambar setinggi isinya, bukan nol.
    @Test
    func fullHeightBackendStyleStillRenders() async throws {
        let html = "<style>html, body { height: 100%; }</style><p>Syarat dan ketentuan.</p>"
        let window = showSheet(html: html) {}
        defer { window.isHidden = true }
        let webView = try #require(window.descendants(of: WKWebView.self).first)
        await waitUntil(timeout: 10) { webView.bounds.height > .zero }
    }

    /// Tinggi dari batas bawah isi sama dengan `scrollHeight` WebKit untuk dokumen biasa: margin paragraf pertama dan
    /// terakhir ikut terhitung, jadi tidak ada isi yang terpotong di bawah frame.
    @Test
    func renderedHeightKeepsTheWholeDocument() async throws {
        let window = showSheet(paragraphs: 3) {}
        defer { window.isHidden = true }
        let webView = try #require(window.descendants(of: WKWebView.self).first)
        await waitUntil(timeout: 10) { webView.bounds.height > .zero }
        let scrollHeight = try await webView.evaluateJavaScript("document.documentElement.scrollHeight") as? CGFloat
        #expect(scrollHeight == webView.bounds.height)
    }

    /// Elemen tersembunyi dengan `margin: auto` (margin terhitung "auto", bukan angka) tidak menggagalkan ukuran, jadi
    /// dokumen tetap tergambar dan terbaca.
    @Test
    func hiddenAutoMarginElementStillReads() async throws {
        var readCount = 0
        let html = "<p>Syarat dan ketentuan.</p><div style=\"display: none; margin: auto\"></div>"
        let window = showSheet(html: html) { readCount += 1 }
        defer { window.isHidden = true }
        await waitUntil(timeout: 10) { readCount > .zero }
    }

    /// HTML BE berupa teks polos tanpa elemen tetap tergambar setinggi teksnya.
    @Test
    func plainTextBackendStillRenders() async throws {
        let window = showSheet(html: "Syarat dan ketentuan tanpa tag.") {}
        defer { window.isHidden = true }
        let webView = try #require(window.descendants(of: WKWebView.self).first)
        await waitUntil(timeout: 10) { webView.bounds.height > .zero }
    }

    /// Dokumen setinggi spinner: tinggi wadah tidak berubah saat dokumen menggantikan spinner, tetapi tetap terbaca.
    @Test
    func documentAsTallAsTheSpinnerIsRead() async throws {
        let spinner = UIHostingController(rootView: HTMLContent(html: String(), onOpenLink: { _ in }))
        let spinnerHeight = spinner.sizeThatFits(in: CGSize(width: 320, height: CGFloat.infinity)).height
        #expect(spinnerHeight > .zero)
        var readCount = 0
        let html = "<div style=\"height: \(spinnerHeight)px\"></div>"
        let window = showSheet(html: html) { readCount += 1 }
        defer { window.isHidden = true }
        let webView = try #require(window.descendants(of: WKWebView.self).first)
        await waitUntil(timeout: 10) { webView.bounds.height == spinnerHeight }
        await waitUntil { readCount > .zero }
    }
}

// MARK: - Helpers

private extension HTMLContentTests {
    func showSheet(paragraphs: Int, onReadToEnd: @escaping () -> Void) -> UIWindow {
        showSheet(
            html: String(repeating: "<p>Syarat dan ketentuan yang panjang.</p>", count: paragraphs),
            onReadToEnd: onReadToEnd
        )
    }

    func showSheet(html: String, onReadToEnd: @escaping () -> Void) -> UIWindow {
        let sheet = BottomSheet(
            closeLabel: "Tutup",
            bottomInset: .zero,
            maxHeight: 400,
            onClose: {},
            content: { HTMLContent(html: html, onOpenLink: { _ in }, onReadToEnd: onReadToEnd) }
        )
        let window = UIWindow(frame: CGRect(x: 0, y: 0, width: 320, height: 640))
        window.rootViewController = UIHostingController(rootView: sheet)
        window.makeKeyAndVisible()
        window.rootViewController?.view.layoutIfNeeded()
        return window
    }
}
