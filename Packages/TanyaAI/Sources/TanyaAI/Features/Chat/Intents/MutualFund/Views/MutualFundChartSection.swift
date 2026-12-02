//
//  MutualFundChartSection.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import DesignKit
import SwiftUI

/// Perubahan NAB periode terpilih, grafik, dan chip periode. Selama grafik dimuat tingginya tetap, supaya kartu tidak
/// melompat saat periode diganti.
@MainActor
struct MutualFundChartSection: View {
    @Environment(\.locale) private var locale
    @Environment(\.designColors) private var colors
    @Environment(\.accessibilityReduceMotion) private var isReduceMotionEnabled
    let review: MutualFundReview
    let flow: MutualFundFlow

    var body: some View {
        VStack(alignment: .leading, spacing: FigmaSize.spacingMedium.scaledToArtwork) {
            chart
            periods
        }
    }

    @ViewBuilder
    private var chart: some View {
        switch review.chart {
        case .loading:
            IntentCardLoading(minHeight: chartHeight)
        case .loaded(let chart):
            loaded(chart)
        case .failed:
            MutualFundFailure(message: .mutualFundChartFailed, onRetry: flow.retryChart)
                .frame(minHeight: chartHeight)
        }
    }

    /// Perubahan dihitung dari titik grafik; label, rentang, dan warna dari respons BE apa adanya.
    @ViewBuilder
    private func loaded(_ chart: MutualFundChart) -> some View {
        let change = changeText(chart)
        if let change, let amount = chart.change {
            ToneBadge(text: change, tone: amount < .zero ? .negative : .positive)
        }
        if chart.points.isEmpty {
            StatusCaption(text: String(ChatCopy.mutualFundChartFailed, locale: locale))
                .frame(minHeight: chartHeight)
        } else {
            let scale = MutualFundChartScale(chart: chart)
            LineChart(
                values: scale.values,
                range: scale.range,
                valueLabels: chart.axisLabels.map {
                    LineChartValueLabel(value: MutualFundChartScale.double($0.value), text: $0.text)
                },
                pointLabels: pointLabels(chart),
                lineColor: Color(hex: chart.lineColor, fallback: colors.colorsOutlineRed),
                fillColors: fillColors(chart)
            )
            .accessibilityLabel(chartLabel(change: change ?? String()))
            .accessibilityIdentifier(ChatElementIdentifier.mutualFundChart)
        }
    }

    /// Chip terpilih selalu digeser ke dalam layar, termasuk saat detail dibuka dengan periode di ujung kanan.
    private var periods: some View {
        ScrollViewReader { proxy in
            ScrollView(.horizontal, showsIndicators: false) {
                HStack(spacing: FigmaSize.spacingMedium.scaledToArtwork) {
                    ForEach(MutualFundPeriod.allCases, id: \.self) { period in
                        ChoiceChip(title: String(period.title, locale: locale), isSelected: review.period == period) {
                            flow.select(period)
                        }
                        .id(period)
                    }
                }
            }
            .onAppear { proxy.scrollTo(review.period) }
            .onChange(of: review.period) { period in
                withAnimation(isReduceMotionEnabled ? nil : .default) { proxy.scrollTo(period) }
            }
        }
    }
}

// MARK: - Helpers

private extension MutualFundChartSection {
    var chartHeight: CGFloat { CustomSizes.LineChart.height.scaledToArtwork }

    func changeText(_ chart: MutualFundChart) -> String? {
        guard let change = chart.change, let percent = chart.changePercent else { return nil }
        return MutualFundFormat.change(change, percent: percent, currency: review.product.currency, locale: locale)
    }

    /// `xAxis.label` BE yang tidak kosong, di bawah titiknya.
    func pointLabels(_ chart: MutualFundChart) -> [LineChartPointLabel] {
        chart.points.enumerated().compactMap { index, point in
            point.label.isEmpty ? nil : LineChartPointLabel(index: index, text: point.label)
        }
    }

    /// `gradientColor` BE; kosong = gradasi bawaan `LineChart`.
    func fillColors(_ chart: MutualFundChart) -> [Color]? {
        guard !chart.gradientColors.isEmpty else { return nil }
        return chart.gradientColors.map { Color(hex: $0) }
    }

    func chartLabel(change: String) -> String {
        String(
            format: String(ChatCopy.mutualFundChartLabel, locale: locale),
            locale: locale,
            String(review.period.title, locale: locale),
            change
        )
    }
}
