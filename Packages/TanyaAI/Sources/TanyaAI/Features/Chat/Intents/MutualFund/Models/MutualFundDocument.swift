//
//  MutualFundDocument.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Dokumen produk yang bisa diunduh, mis. prospektus. `title` dari BE ("Prospektus"); `url` diteruskan ke host apa
/// adanya lewat `MutualFundService.download(_:)`.
public struct MutualFundDocument: Identifiable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let url: URL

    public init(id: String, title: String, url: URL) {
        self.id = id
        self.title = title
        self.url = url
    }

    /// Nama salinan lokal: judul dokumen (tampil sebagai judul QuickLook) dengan ekstensi dari `url`, PDF bila `url`
    /// tidak punya ekstensi, karena QuickLook mengenali jenis file dari ekstensinya. Garis miring dan titik dua diganti
    /// tanda hubung supaya judul tidak terbaca sebagai folder.
    var fileName: String {
        let name = title.components(separatedBy: MutualFundRules.fileNameReservedCharacters)
            .joined(separator: MutualFundRules.fileNameReplacement)
        let fallback = name.isEmpty ? id : name
        let pathExtension = url.pathExtension.isEmpty ? MutualFundRules.documentExtension : url.pathExtension
        return (fallback as NSString).appendingPathExtension(pathExtension) ?? fallback
    }
}
