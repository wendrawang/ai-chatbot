//
//  StepCard.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI

/// Kartu alur bertahap di antara pesan: `StepProgress` di atas (judul, nama langkah, penghitung, bar), lalu isi langkah
/// dari pemakai. Tinggi kartu mengikuti isi, jadi berganti langkah membuat kartu memanjang atau memendek. Permukaan dan
/// padding dalam milik kartu ini; isi tidak perlu menambah padding sendiri.
/// TODO: Konfirmasi jarak dan permukaan kartu dengan Figma; sementara sama dengan `NoticeCard`.
@MainActor
public struct StepCard<Content: View>: View {
    private let title: String
    private let step: String
    private let counter: String
    private let current: Int
    private let total: Int
    private let content: Content

    public init(
        title: String,
        step: String,
        counter: String,
        current: Int,
        total: Int,
        @ViewBuilder content: () -> Content
    ) {
        self.title = title
        self.step = step
        self.counter = counter
        self.current = current
        self.total = total
        self.content = content()
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: FigmaSize.spacingLarge.scaledToArtwork) {
            StepProgress(title: title, step: step, counter: counter, current: current, total: total)
            content
        }
        .padding(FigmaSize.spacingLarge.scaledToArtwork)
        .frame(maxWidth: .infinity, alignment: .leading)
        // Sama dengan `NoticeCard`: kartu dengan bayangan, tanpa garis tepi.
        .cardStyle(isOutlined: false)
        .accessibilityElement(children: .contain)
    }
}
