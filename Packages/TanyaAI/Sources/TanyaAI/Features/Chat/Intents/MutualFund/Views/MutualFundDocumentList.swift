//
//  MutualFundDocumentList.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import DesignKit
import SwiftUI

/// Dokumen produk dua per baris (mis. Prospektus | Fund Fact Sheet); dokumen terakhir yang sendirian selebar kartu
/// (mis. Asuransi Reksa Dana Berjangka). Ketuk = host mengunduh dan menampilkan dokumennya.
@MainActor
struct MutualFundDocumentList: View {
    let documents: [MutualFundDocument]
    let onOpen: (MutualFundDocument) -> Void

    var body: some View {
        VStack(spacing: FigmaSize.spacingMedium.scaledToArtwork) {
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                HStack(spacing: FigmaSize.spacingMedium.scaledToArtwork) {
                    ForEach(row) { document in
                        IconTextButton(title: document.title, icon: .download) { onOpen(document) }
                    }
                }
                // Tinggi baris = tombol tertinggi, jadi pasangan tombol sama tinggi.
                .fixedSize(horizontal: false, vertical: true)
            }
        }
    }

    /// Dokumen dikelompokkan berpasangan sesuai urutan BE.
    private var rows: [[MutualFundDocument]] {
        stride(from: Int.zero, to: documents.count, by: MutualFundRules.documentsPerRow).map {
            Array(documents[$0..<min($0 + MutualFundRules.documentsPerRow, documents.count)])
        }
    }
}
