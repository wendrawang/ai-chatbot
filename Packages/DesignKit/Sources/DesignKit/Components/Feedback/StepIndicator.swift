//
//  StepIndicator.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI

/// Penanda langkah alur bertahap: langkah aktif = lingkaran gelap berangka, langkah yang sudah lewat = lingkaran hijau
/// bercentang, langkah berikutnya = titik abu-abu, disambung garis tipis selebar wadah. `current` mulai dari satu dan
/// dipotong ke rentang `1...total`. VoiceOver membaca `accessibilityText` dari pemakai, mis. "Langkah 1 dari 5".
/// TODO: Konfirmasi ukuran lingkaran, titik, garis, dan warna langkah yang sudah lewat dengan Figma; sementara dari
/// foto Figma yang terpotong.
@MainActor
public struct StepIndicator: View {
    @Environment(\.designColors) private var colors
    private let current: Int
    private let total: Int
    private let accessibilityText: String

    public init(current: Int, total: Int, accessibilityText: String) {
        self.current = current
        self.total = total
        self.accessibilityText = accessibilityText
    }

    public var body: some View {
        HStack(spacing: FigmaSize.spacingSmall.scaledToArtwork) {
            ForEach(steps, id: \.self) { step in
                if step != steps.first {
                    connector
                }
                marker(for: step)
            }
        }
        .frame(maxWidth: .infinity)
        .accessibilityElement()
        .accessibilityLabel(accessibilityText)
    }

    @ViewBuilder
    private func marker(for step: Int) -> some View {
        if step == activeStep {
            Text(String(step))
                .designFont(.captionStrong)
                .foregroundColor(colors.colorsTextPrimaryLight)
                .frame(width: activeSize, height: activeSize)
                .background(Circle().fill(colors.colorsTextPrimaryDark))
        } else if step < activeStep {
            Image(DesignIcon.checkmark).resizable().scaledToFit()
                .padding(CustomSizes.StepIndicator.checkInset.scaledToArtwork)
                .foregroundColor(colors.colorsIconLight)
                .frame(width: activeSize, height: activeSize)
                .background(Circle().fill(colors.colorsIconSuccess))
        } else {
            Circle()
                .fill(CustomColors.Stroke.color)
                .frame(width: dotSize, height: dotSize)
        }
    }

    private var connector: some View {
        Capsule()
            .fill(CustomColors.Stroke.color)
            .frame(maxWidth: .infinity)
            .frame(height: CustomSizes.StepIndicator.line.scaledToArtwork)
    }
}

// MARK: - Helpers

extension StepIndicator {
    /// Nomor langkah 1...total; kosong bila `total` bukan bilangan positif.
    var steps: [Int] {
        guard total > .zero else { return [] }
        return Array((Int.zero...total).dropFirst())
    }

    /// Langkah aktif yang sudah dipotong ke rentang langkah.
    var activeStep: Int {
        min(max(current, steps.first ?? .zero), total)
    }
}

private extension StepIndicator {
    var activeSize: CGFloat { CustomSizes.StepIndicator.active.scaledToArtwork }

    var dotSize: CGFloat { CustomSizes.StepIndicator.dot.scaledToArtwork }
}
