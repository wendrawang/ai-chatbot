//
//  HTMLWebView.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI
import WebKit

/// `WKWebView` untuk `HTMLContent`: tanpa scroll sendiri (wadah pemakai yang menggulir), latar transparan, JavaScript
/// isi dimatikan, data tidak disimpan. Lebar yang berubah membuat tinggi diukur ulang. Delegate dan pengamatan ukuran
/// diputus saat view dibongkar.
struct HTMLWebView: UIViewRepresentable {
    let document: String
    let baseURL: URL?
    let onHeightChange: (CGFloat) -> Void
    let onOpenLink: (URL) -> Void

    func makeCoordinator() -> HTMLContentCoordinator {
        HTMLContentCoordinator(onHeightChange: onHeightChange, onOpenLink: onOpenLink)
    }

    func makeUIView(context: Context) -> WKWebView {
        let configuration = WKWebViewConfiguration()
        configuration.websiteDataStore = .nonPersistent()
        configuration.defaultWebpagePreferences.allowsContentJavaScript = false
        let webView = WKWebView(frame: .zero, configuration: configuration)
        webView.isOpaque = false
        webView.backgroundColor = .clear
        webView.scrollView.backgroundColor = .clear
        webView.scrollView.isScrollEnabled = false
        webView.navigationDelegate = context.coordinator
        context.coordinator.observeResize(of: webView)
        return webView
    }

    func updateUIView(_ webView: WKWebView, context: Context) {
        context.coordinator.onHeightChange = onHeightChange
        context.coordinator.onOpenLink = onOpenLink
        guard context.coordinator.loadedHTML != document else { return }
        context.coordinator.loadedHTML = document
        context.coordinator.measuredWidth = nil
        webView.loadHTMLString(document, baseURL: baseURL)
    }

    static func dismantleUIView(_ webView: WKWebView, coordinator: HTMLContentCoordinator) {
        webView.stopLoading()
        webView.navigationDelegate = nil
        coordinator.resizeObservation = nil
    }
}
