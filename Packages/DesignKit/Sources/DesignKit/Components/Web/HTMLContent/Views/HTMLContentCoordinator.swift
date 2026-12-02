//
//  HTMLContentCoordinator.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

import WebKit

/// Delegate navigasi `HTMLWebView`: setelah dokumen selesai dimuat, tinggi isi dibaca dan diteruskan; tautan yang
/// diketuk tidak dibuka di web view, tetapi diteruskan ke pemakai. Class karena WebKit mewajibkan `NSObject`.
@MainActor
final class HTMLContentCoordinator: NSObject, WKNavigationDelegate {
    var onHeightChange: (CGFloat) -> Void
    var onOpenLink: (URL) -> Void
    /// HTML yang terakhir dimuat, supaya update SwiftUI dengan isi sama tidak memuat ulang.
    var loadedHTML: String?

    init(onHeightChange: @escaping (CGFloat) -> Void, onOpenLink: @escaping (URL) -> Void) {
        self.onHeightChange = onHeightChange
        self.onOpenLink = onOpenLink
    }

    func webView(_ webView: WKWebView, didFinish navigation: WKNavigation?) {
        webView.evaluateJavaScript(HTMLTemplate.heightScript) { [weak self] result, _ in
            guard let height = result as? CGFloat else { return }
            Task { @MainActor in self?.onHeightChange(height) }
        }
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
