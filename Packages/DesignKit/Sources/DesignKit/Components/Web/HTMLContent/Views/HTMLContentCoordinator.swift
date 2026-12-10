//
//  HTMLContentCoordinator.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

import WebKit

/// Delegate navigasi `HTMLWebView`: setelah dokumen selesai dimuat, tinggi isi dibaca dan diteruskan; begitu lebar
/// web view berubah (rotasi, layout adaptif) teks membungkus ulang, jadi tingginya dibaca lagi. Tautan yang diketuk
/// tidak dibuka di web view, tetapi diteruskan ke pemakai. Class karena WebKit mewajibkan `NSObject`.
@MainActor
final class HTMLContentCoordinator: NSObject, WKNavigationDelegate {
    var onHeightChange: (CGFloat) -> Void
    var onOpenLink: (URL) -> Void
    /// HTML yang terakhir dimuat, supaya update SwiftUI dengan isi sama tidak memuat ulang.
    var loadedHTML: String?
    /// Lebar web view saat tinggi terakhir dibaca; nil = dokumen belum selesai dimuat, jadi belum boleh diukur.
    var measuredWidth: CGFloat?
    /// Pengamatan ukuran isi web view; WebKit memperbaruinya setelah dokumen ditata ulang pada lebar baru.
    var resizeObservation: NSKeyValueObservation?

    init(onHeightChange: @escaping (CGFloat) -> Void, onOpenLink: @escaping (URL) -> Void) {
        self.onHeightChange = onHeightChange
        self.onOpenLink = onOpenLink
    }

    /// Ukuran isi berubah juga saat frame tingginya diganti; yang diukur ulang hanya perubahan lebar.
    func observeResize(of webView: WKWebView) {
        resizeObservation = webView.scrollView.observe(\.contentSize) { [weak self, weak webView] _, _ in
            Task { @MainActor in
                guard let self, let webView else { return }
                self.remeasureIfResized(webView)
            }
        }
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation?) {
        measure(webView)
    }

    func webView(
        _ webView: WKWebView,
        decidePolicyFor navigationAction: WKNavigationAction,
        decisionHandler: @escaping @MainActor (WKNavigationActionPolicy) -> Void
    ) {
        guard navigationAction.navigationType == .linkActivated, let url = navigationAction.request.url else {
            return decisionHandler(.allow)
        }
        onOpenLink(url)
        decisionHandler(.cancel)
    }
}

// MARK: - Helpers

private extension HTMLContentCoordinator {
    func remeasureIfResized(_ webView: WKWebView) {
        guard let measuredWidth, webView.bounds.width != measuredWidth else { return }
        measure(webView)
    }

    func measure(_ webView: WKWebView) {
        measuredWidth = webView.bounds.width
        webView.evaluateJavaScript(HTMLTemplate.heightScript) { [weak self] result, _ in
            guard let height = result as? CGFloat else { return }
            Task { @MainActor in self?.onHeightChange(height) }
        }
    }
}
