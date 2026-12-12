//
//  ChatAttachmentFileTests.swift
//  TanyaAI
//
//  Created by Wendra on 27/11/26.
//

import Foundation
import Testing

@testable import TanyaAI

/// Nama, jenis ikon, dan MIME lampiran dibaca dari nama file salinannya.
struct ChatAttachmentFileTests {
    @Test(arguments: [
        ("Slip.pdf", false, "application/pdf"),
        ("IMG_0001.heic", true, "image/heic"),
        ("foto.JPG", true, "image/jpeg"),
        ("data.zzz", false, ChatWire.fallbackMIMEType)
    ])
    func kindAndMIMEFollowTheExtension(name: String, isImage: Bool, mimeType: String) {
        let file = ChatAttachmentFile(url: URL(fileURLWithPath: "/tmp/salinan").appendingPathComponent(name))
        #expect(file.name == name)
        #expect(file.isImage == isImage)
        #expect(file.mimeType == mimeType)
    }
}
