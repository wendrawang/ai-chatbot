//
//  IntentCardLoading.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import DesignKit
import SwiftUI

/// Loading satu bagian di dalam kartu intent (mis. daftar produk, detail, grafik): spinner `LoadingIndicator`, bukan
/// titik jawaban bot. `minHeight` menahan tinggi bagian yang dimuat (mis. tinggi grafik) supaya kartu tidak melompat;
/// `alignment` menaruh spinner di tengah bagian besar atau di kiri untuk bagian satu baris.
@MainActor
struct IntentCardLoading: View {
    @Environment(\.locale) private var locale
    var minHeight: CGFloat = .zero
    var alignment = Alignment.center

    var body: some View {
        LoadingIndicator()
            .padding(.vertical, FigmaSize.spacingMedium.scaledToArtwork)
            .frame(maxWidth: .infinity, minHeight: minHeight, alignment: alignment)
            .accessibilityElement()
            .accessibilityLabel(String(ChatCopy.answerLoading, locale: locale))
    }
}
