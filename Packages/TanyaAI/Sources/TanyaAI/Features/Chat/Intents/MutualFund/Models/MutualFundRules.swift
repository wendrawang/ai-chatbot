//
//  MutualFundRules.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Aturan tampilan kartu reksa dana yang bukan ukuran desain.
enum MutualFundRules {
    /// Produk yang tampil sebelum "Lihat semua".
    static let previewCount = 5
    /// Dokumen produk per baris di langkah informasi produk.
    static let documentsPerRow = 2
    /// Nilai persen ke pecahan untuk format persen.
    static let percentScale: Double = 100
    /// Ekstensi salinan dokumen bila URL-nya tanpa ekstensi; dokumen produk dari BE berupa PDF.
    static let documentExtension = "pdf"
    /// Karakter judul dokumen yang tidak boleh ada di nama file beserta penggantinya.
    static let fileNameReservedCharacters = CharacterSet(charactersIn: "/:")
    static let fileNameReplacement = "-"
}
