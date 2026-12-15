//
//  MutualFundCard.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import DesignKit
import SwiftUI

/// Form pembelian reksa dana di bawah pesan bot, memakai wadah bersama `IntentStepCard`: isinya berganti per langkah.
/// Dibatalkan atau berhasil = kartu status. Tinggi kartu mengikuti isi langkah; table mengukur ulang baris setiap
/// `flow.state` berubah.
@MainActor
struct MutualFundCard: View {
    @ObservedObject var flow: MutualFundFlow
    /// Membuka bottom sheet milik kartu ini (pilihan, syarat & ketentuan, PIN).
    let onSheet: (MutualFundSheetRequest) -> Void
    /// Membuka salinan lokal dokumen produk di QuickLook milik halaman.
    let onPreview: (URL) -> Void

    var body: some View {
        switch flow.state.outcome {
        case .cancelled:
            MutualFundStatusCard(kind: .cancelled)
        case .purchased(let receipt):
            MutualFundStatusCard(kind: .purchased(receipt)) {
                flow.openTransactionReceipt(successID: receipt.successID)
            }
        case nil:
            form
        }
    }

    private var form: some View {
        IntentStepCard(
            title: .mutualFundTitle,
            subtitle: .mutualFundSubtitle,
            stage: flow.state.stage,
            step: flow.state.step,
            identifiers: IntentStepCardIdentifiers(
                loading: ChatElementIdentifier.mutualFundLoading,
                card: ChatElementIdentifier.mutualFundCard
            )
        ) {
            content
        }
    }

    @ViewBuilder
    private var content: some View {
        if let purchase = flow.state.purchase {
            MutualFundPurchaseSection(purchase: purchase, flow: flow, onSheet: onSheet)
        } else if let review = flow.state.review {
            MutualFundReviewSection(
                review: review,
                flow: flow,
                downloadingDocumentID: flow.downloadingDocumentID,
                onPreview: onPreview
            )
        } else {
            MutualFundCatalogSection(catalog: flow.state.catalog, flow: flow) { onSheet(.choices($0)) }
        }
    }
}
