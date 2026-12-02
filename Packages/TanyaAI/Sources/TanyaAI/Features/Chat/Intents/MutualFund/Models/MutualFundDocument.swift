//
//  MutualFundDocument.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Dokumen produk yang bisa diunduh, mis. prospektus. `title` dari BE ("Prospektus"); diteruskan kembali ke host apa
/// adanya lewat `MutualFundService.openDocument(_:)`.
public struct MutualFundDocument: Identifiable, Equatable, Sendable {
    public let id: String
    public let title: String
    public let url: URL

    public init(id: String, title: String, url: URL) {
        self.id = id
        self.title = title
        self.url = url
    }
}
