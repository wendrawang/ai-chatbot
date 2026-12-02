//
//  LineChart.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI

/// Grafik garis statis dengan area bergradasi di bawahnya, label sumbu Y di kanan, dan label awal-akhir sumbu X di
/// bawah. Digambar sendiri dengan `Path` karena Swift Charts baru ada di iOS 16. Tanpa geser/tooltip.
/// `yLabels` berurutan dari atas ke bawah dan tersebar rata di tinggi grafik, jadi pemakai menyusunnya dari `range`
/// yang sama. Label sudah diformat pemakai. VoiceOver membaca `accessibilityLabel` dari pemakai.
/// TODO: Konfirmasi tinggi, tebal garis, dan warna dengan Figma; sementara dari foto app existing.
@MainActor
public struct LineChart: View {
    @Environment(\.designColors) private var colors
    private let values: [Double]
    private let range: ClosedRange<Double>
    private let yLabels: [String]
    private let startLabel: String
    private let endLabel: String

    public init(
        values: [Double],
        range: ClosedRange<Double>,
        yLabels: [String],
        startLabel: String,
        endLabel: String
    ) {
        self.values = values
        self.range = range
        self.yLabels = yLabels
        self.startLabel = startLabel
        self.endLabel = endLabel
    }

    public var body: some View {
        VStack(alignment: .leading, spacing: FigmaSize.spacingMedium.scaledToArtwork) {
            HStack(alignment: .top, spacing: FigmaSize.spacingMedium.scaledToArtwork) {
                plot
                yAxis
            }
            xAxis
        }
        .accessibilityElement(children: .ignore)
    }

    private var plot: some View {
        ZStack {
            LineChartShape(values: values, range: range, isClosed: true)
                .fill(
                    LinearGradient(colors: [colors.colorsSurfaceWarning, .clear], startPoint: .top, endPoint: .bottom))
            LineChartShape(values: values, range: range, isClosed: false)
                .stroke(
                    colors.colorsOutlineRed,
                    style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round)
                )
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
    }

    private var yAxis: some View {
        VStack(alignment: .trailing, spacing: .zero) {
            ForEach(Array(yLabels.enumerated()), id: \.offset) { index, label in
                axisText(label)
                if index != yLabels.indices.last {
                    Spacer(minLength: .zero)
                }
            }
        }
        .frame(height: height)
        .fixedSize(horizontal: true, vertical: false)
    }

    private var xAxis: some View {
        HStack(spacing: FigmaSize.spacingMedium.scaledToArtwork) {
            axisText(startLabel)
            Spacer(minLength: .zero)
            axisText(endLabel)
        }
    }

    private func axisText(_ text: String) -> some View {
        Text(text)
            .designFont(.caption)
            .foregroundColor(colors.colorsTextSecondary)
            .lineLimit(CustomTextLines.axisLabel)
    }
}

// MARK: - Helpers

private extension LineChart {
    var height: CGFloat { CustomSizes.LineChart.height.scaledToArtwork }

    var lineWidth: CGFloat { CustomSizes.LineChart.lineWidth.scaledToArtwork }
}
