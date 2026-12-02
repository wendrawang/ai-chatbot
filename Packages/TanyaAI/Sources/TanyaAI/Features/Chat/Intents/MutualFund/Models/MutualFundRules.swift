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
    /// Perubahan periode butuh lebih dari satu titik grafik.
    static let minimumChangePoints = 1
    /// Perubahan nominal ke persen.
    static let percentScale: Decimal = 100
}
