//
//  MutualFundTermsSheet.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI

/// Sheet syarat & ketentuan reksa dana: `IntentTermsSheet` yang membaca isi dari `flow`. Tautan diteruskan ke host
/// lewat `MutualFundService.openLink(_:)`.
@MainActor
struct MutualFundTermsSheet: View {
    @ObservedObject var flow: MutualFundFlow
    let onClose: () -> Void

    var body: some View {
        IntentTermsSheet(
            terms: flow.terms,
            onLoad: { await flow.loadTerms() },
            onOpenLink: flow.openLink,
            onAgree: flow.acceptTerms,
            onClose: onClose
        )
    }
}
