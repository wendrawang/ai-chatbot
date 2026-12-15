//
//  SandboxDocumentPDF.swift
//  TanyaAISandboxApp
//
//  Created by Wendra on 15/12/26.
//

import UIKit

/// PDF satu halaman berisi judul dokumen, pengganti isi yang diunduh host di `--mutual-fund-demo`.
enum SandboxDocumentPDF {
    static func data(title: String) -> Data {
        let page = SandboxOptions.documentPage
        return UIGraphicsPDFRenderer(bounds: page).pdfData { context in
            context.beginPage()
            let font = UIFont.boldSystemFont(ofSize: SandboxOptions.documentFontSize)
            NSAttributedString(string: title, attributes: [.font: font])
                .draw(in: page.insetBy(dx: SandboxOptions.documentMargin, dy: SandboxOptions.documentMargin))
        }
    }
}
