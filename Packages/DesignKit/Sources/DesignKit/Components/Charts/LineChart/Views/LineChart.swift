//
//  LineChart.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI

/// Grafik garis statis dengan area bergradasi di bawahnya, label sumbu Y di kanan, dan label sumbu X di bawah. Digambar
/// sendiri dengan `Path` karena Swift Charts baru ada di iOS 16. Tanpa geser/tooltip.
/// Label Y diletakkan setinggi nilainya pada `range`, label X di bawah titiknya (titik pertama rata kiri, titik
/// terakhir rata kanan, sisanya di tengah). Teks dan warna dari pemakai, mis. dari respons BE; warna nil = token merah
/// DesignKit.
/// VoiceOver membaca `accessibilityLabel` dari pemakai.
/// TODO: Konfirmasi tinggi dan tebal garis dengan Figma; sementara dari foto app existing.
@MainActor
public struct LineChart: View {
    @Environment(\.designColors) private var colors
    private let values: [Double]
    private let range: ClosedRange<Double>
    private let valueLabels: [LineChartValueLabel]
    private let pointLabels: [LineChartPointLabel]
    private let lineColor: Color?
    private let fillColors: [Color]?

    public init(
        values: [Double],
        range: ClosedRange<Double>,
        valueLabels: [LineChartValueLabel],
        pointLabels: [LineChartPointLabel],
        lineColor: Color? = nil,
        fillColors: [Color]? = nil
    ) {
        self.values = values
        self.range = range
        self.valueLabels = valueLabels
        self.pointLabels = pointLabels
        self.lineColor = lineColor
        self.fillColors = fillColors
    }

    public var body: some View {
        // Garis dan label X satu kolom, jadi label X sejajar dengan titiknya; label Y di kolom kanan.
        HStack(alignment: .top, spacing: FigmaSize.spacingMedium.scaledToArtwork) {
            VStack(alignment: .leading, spacing: FigmaSize.spacingMedium.scaledToArtwork) {
                plot
                xAxis
            }
            yAxis
        }
        .accessibilityElement(children: .ignore)
    }

    private var plot: some View {
        ZStack {
            LineChartShape(values: values, range: range, isClosed: true)
                .fill(LinearGradient(colors: gradient, startPoint: .top, endPoint: .bottom))
            LineChartShape(values: values, range: range, isClosed: false)
                .stroke(stroke, style: StrokeStyle(lineWidth: lineWidth, lineCap: .round, lineJoin: .round))
        }
        .frame(maxWidth: .infinity)
        .frame(height: height)
    }

    /// Lebar kolom = label terlebar (teks tersembunyi). Tiap label digambar di garis setinggi nol pada posisi nilainya,
    /// jadi teksnya tepat di tengah garis nilai itu.
    private var yAxis: some View {
        ZStack(alignment: .topTrailing) {
            ZStack {
                ForEach(Array(valueLabels.enumerated()), id: \.offset) { _, label in
                    axisText(label.text).hidden()
                }
            }
            ForEach(Array(valueLabels.enumerated()), id: \.offset) { _, label in
                Color.clear
                    .frame(height: .zero)
                    .overlay(alignment: .trailing) { axisText(label.text).fixedSize() }
                    .offset(y: LineChartShape.position(of: label.value, in: plotRect, range: range))
            }
        }
        .frame(height: height, alignment: .top)
        .fixedSize(horizontal: true, vertical: false)
    }

    /// Satu baris setinggi teks; label diletakkan di bawah titiknya lewat lebar baris.
    private var xAxis: some View {
        axisText(String())
            .hidden()
            .frame(maxWidth: .infinity)
            .overlay {
                GeometryReader { proxy in
                    ForEach(Array(pointLabels.enumerated()), id: \.offset) { _, label in
                        pointLabel(label, width: proxy.size.width)
                    }
                }
            }
    }

    private func pointLabel(_ label: LineChartPointLabel, width: CGFloat) -> some View {
        axisText(label.text)
            .fixedSize()
            .frame(width: width, alignment: alignment(of: label))
            .offset(x: offset(of: label, width: width))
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

    /// Area garis untuk menghitung posisi label Y; lebarnya tidak berpengaruh.
    var plotRect: CGRect { CGRect(origin: .zero, size: CGSize(width: .zero, height: height)) }

    var stroke: Color { lineColor ?? colors.colorsOutlineRed }

    var gradient: [Color] { fillColors ?? [colors.colorsSurfaceWarning, .clear] }

    var lastIndex: Int { values.indices.last ?? .zero }

    /// Titik pertama dan terakhir menempel ke tepi supaya teksnya tidak terpotong.
    func alignment(of label: LineChartPointLabel) -> Alignment {
        if label.index <= .zero { return .leading }
        if label.index >= lastIndex { return .trailing }
        return .center
    }

    /// Label tengah digeser dari tengah baris ke posisi titiknya.
    func offset(of label: LineChartPointLabel, width: CGFloat) -> CGFloat {
        guard alignment(of: label) == .center, lastIndex > .zero else { return .zero }
        let row = CGRect(origin: .zero, size: CGSize(width: width, height: .zero))
        return row.width * CGFloat(label.index) / CGFloat(lastIndex) - row.midX
    }
}
