//
//  IconTextButtonTests.swift
//  DesignKitTests
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI
import Testing
import UIKit

@testable import DesignKit

/// Selebar wadah dengan ikon di kanan, setinggi baris yang dibatasi pemakai; `.disabled` dari pemakai membuatnya
/// abu-abu.
@MainActor
struct IconTextButtonTests {
    @Test
    func buttonFillsTheWidth() throws {
        try FontFace.registerFonts()
        let button = IconTextButton(title: "Prospektus", icon: .download) {}
        let size = UIHostingController(rootView: button).sizeThatFits(in: CGSize(width: 343, height: 200))
        #expect(size.width == 343)
    }

    /// Pasangan "Prospektus" | "Fund Fact Sheet": tombol pendek ikut setinggi baris yang dibatasi pemakai, jadi judul
    /// yang turun baris tidak membuat tombol sebelahnya lebih pendek.
    @Test
    func buttonTakesTheOfferedRowHeight() throws {
        try FontFace.registerFonts()
        let width: CGFloat = 160
        let short = IconTextButton(title: "Prospektus", icon: .download) {}
        let tall = IconTextButton(title: "Fund Fact Sheet Reksa Dana", icon: .download) {}
        let shortHeight = height(of: short.fixedSize(horizontal: false, vertical: true), width: width)
        let tallHeight = height(of: tall.fixedSize(horizontal: false, vertical: true), width: width)
        try #require(tallHeight > shortHeight)

        let offered = UIHostingController(rootView: short).sizeThatFits(in: CGSize(width: width, height: tallHeight))
        #expect(offered.height == tallHeight)
    }

    @Test
    func disablingGreysTheButton() throws {
        try FontFace.registerFonts()
        let button = IconTextButton(title: "Prospektus", icon: .download) {}
        let disabled = RenderedImage.png(of: button.disabled(true), width: 343)
        try #require(disabled != nil)
        #expect(RenderedImage.png(of: button, width: 343) != disabled)
    }

    /// Spinner menggantikan ikon unduh di tempat yang sama, jadi tombol tidak berubah ukuran selama dokumen diunduh.
    @Test
    func loadingReplacesTheIconWithoutResizingTheButton() throws {
        try FontFace.registerFonts()
        let idle = IconTextButton(title: "Prospektus", icon: .download) {}
        let loading = IconTextButton(title: "Prospektus", icon: .download, isLoading: true) {}
        let fitting = CGSize(width: 160, height: CGFloat.greatestFiniteMagnitude)
        #expect(
            UIHostingController(rootView: loading).sizeThatFits(in: fitting)
                == UIHostingController(rootView: idle).sizeThatFits(in: fitting)
        )
        let idleImage = try #require(RenderedImage.png(of: idle, width: 343))
        let loadingImage = try #require(RenderedImage.png(of: loading, width: 343))
        #expect(loadingImage != idleImage)
    }

    private func height(of view: some View, width: CGFloat) -> CGFloat {
        let fitting = CGSize(width: width, height: .greatestFiniteMagnitude)
        return UIHostingController(rootView: view).sizeThatFits(in: fitting).height
    }
}
