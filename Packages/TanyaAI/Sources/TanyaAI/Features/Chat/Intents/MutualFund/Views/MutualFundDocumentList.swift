//
//  MutualFundDocumentList.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import DesignKit
import SwiftUI

/// Dokumen produk dua per baris, satu kartu per baris dengan garis vertikal di antara pasangan (mis. Prospektus | Fund
/// Fact Sheet); dokumen terakhir yang sendirian mendapat kartu selebar wadah (mis. Asuransi Reksa Dana Berjangka).
/// Ketuk = host mengunduh dokumennya lalu QuickLook menampilkannya. Selama `downloadingID` diunduh, ikon tombolnya
/// menjadi spinner dan tombol dokumen lain nonaktif; tombol itu sendiri tidak diredupkan supaya spinner tetap jelas,
/// dan ketukan ulang diabaikan flow.
@MainActor
struct MutualFundDocumentList: View {
    let documents: [MutualFundDocument]
    let downloadingID: String?
    let onOpen: (MutualFundDocument) -> Void

    var body: some View {
        VStack(spacing: FigmaSize.spacingMedium.scaledToArtwork) {
            ForEach(Array(rows.enumerated()), id: \.offset) { _, row in
                HStack(spacing: .zero) {
                    ForEach(Array(row.enumerated()), id: \.element.id) { index, document in
                        separator(isShown: index > .zero)
                        IconTextButton(
                            title: document.title,
                            icon: .download,
                            isLoading: document.id == downloadingID
                        ) { onOpen(document) }
                        .disabled(downloadingID != nil && document.id != downloadingID)
                    }
                }
                // Tinggi baris = tombol tertinggi, jadi pasangan tombol sama tinggi.
                .fixedSize(horizontal: false, vertical: true)
                .cardStyle(isElevated: false)
            }
        }
    }

    /// Garis di antara dua dokumen dalam satu kartu, tidak menyentuh tepi atas dan bawah kartu.
    @ViewBuilder
    private func separator(isShown: Bool) -> some View {
        if isShown {
            SeparatorLine(axis: .vertical)
                .padding(.vertical, FigmaSize.spacingLarge.scaledToArtwork)
        }
    }

    /// Dokumen dikelompokkan berpasangan sesuai urutan BE.
    private var rows: [[MutualFundDocument]] {
        stride(from: Int.zero, to: documents.count, by: MutualFundRules.documentsPerRow).map {
            Array(documents[$0..<min($0 + MutualFundRules.documentsPerRow, documents.count)])
        }
    }
}
