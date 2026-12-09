//
//  HTMLTemplate.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI
import UIKit

/// Dokumen HTML pembungkus isi dari pemakai. `document`: viewport selebar layar, Fira Sans dari bundle DesignKit
/// (`@font-face` relatif ke folder font yang menjadi base URL), ukuran dan warna teks dari token, tanpa margin.
/// `originalDocument`: isi apa adanya dengan viewport dan tanpa margin saja. Juga skrip pembaca tinggi isi. String di
/// sini format HTML/CSS/JS, bukan copy.
enum HTMLTemplate {
    /// Batas bawah isi, bukan tinggi viewport: `scrollHeight`, atau tinggi `html`/`body` yang dipasang `height: 100%`
    /// oleh HTML BE, tidak pernah lebih kecil dari frame web view, jadi dokumen yang memendek (lebar bertambah) tidak
    /// terbaca. Yang diambil: tepi bawah teks dan elemen langsung di `body` (termasuk margin bawahnya), ditambah
    /// padding dan border bawah `body`. Nilai CSS yang bukan angka (mis. margin "auto" pada elemen tersembunyi)
    /// dihitung nol, supaya satu NaN tidak menggagalkan seluruh ukuran.
    static let heightScript = """
        (() => {
            const number = (value) => parseFloat(value) || 0;
            const body = document.body;
            const range = document.createRange();
            range.selectNodeContents(body);
            const bottoms = Array.from(body.children, (element) =>
                element.getBoundingClientRect().bottom + number(getComputedStyle(element).marginBottom));
            const style = getComputedStyle(body);
            return Math.max(range.getBoundingClientRect().bottom, ...bottoms)
                + number(style.paddingBottom) + number(style.borderBottomWidth);
        })()
        """
    private static let channelMaximum: CGFloat = 255
    private static let hexChannel = "%02X"

    /// Folder font DesignKit; dipakai sebagai base URL supaya `@font-face` bisa membaca file TTF.
    static var fontDirectory: URL? {
        Bundle.module.url(forResource: FontFace.firaSansRegular.rawValue, withExtension: nil, subdirectory: "Fonts")?
            .deletingLastPathComponent()
    }

    static func document(body: String, fontSize: CGFloat, textColor: Color, linkColor: Color) -> String {
        """
        <!DOCTYPE html><html><head><meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
        <style>
        @font-face { font-family: 'Fira Sans'; src: url('\(FontFace.firaSansRegular.rawValue)'); font-weight: normal; }
        @font-face { font-family: 'Fira Sans'; src: url('\(FontFace.firaSansSemiBold.rawValue)'); font-weight: bold; }
        @font-face { font-family: 'Fira Sans'; src: url('\(FontFace.firaSansItalic.rawValue)'); font-style: italic; }
        html, body { margin: 0; padding: 0; background: transparent; -webkit-text-size-adjust: none; }
        body { font-family: 'Fira Sans', -apple-system, sans-serif; font-size: \(fontSize)px; line-height: 1.5;
               color: \(hex(textColor)); word-wrap: break-word; }
        a { color: \(hex(linkColor)); }
        img { max-width: 100%; height: auto; }
        </style></head><body>\(body)</body></html>
        """
    }

    /// HTML dari BE apa adanya: hanya viewport selebar layar, tanpa margin, latar transparan, dan gambar selebar wadah.
    static func originalDocument(body: String) -> String {
        """
        <!DOCTYPE html><html><head><meta charset="utf-8">
        <meta name="viewport" content="width=device-width, initial-scale=1, maximum-scale=1">
        <style>
        html, body { margin: 0; padding: 0; background: transparent; }
        img { max-width: 100%; height: auto; }
        </style></head><body>\(body)</body></html>
        """
    }

    private static func hex(_ color: Color) -> String {
        var red = CGFloat.zero
        var green = CGFloat.zero
        var blue = CGFloat.zero
        var alpha = CGFloat.zero
        UIColor(color).getRed(&red, green: &green, blue: &blue, alpha: &alpha)
        return "#"
            + [red, green, blue].map { String(format: hexChannel, Int(($0 * channelMaximum).rounded())) }.joined()
    }
}
