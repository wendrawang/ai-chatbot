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
            TypingDots()
                .frame(maxWidth: .infinity, minHeight: chartHeight)
        case .loaded(let chart):
            loaded(chart)
        case .failed:
            MutualFundFailure(message: .mutualFundChartFailed, onRetry: flow.retryChart)
                .frame(minHeight: chartHeight)
        }
    }

    @ViewBuilder
    private func loaded(_ chart: MutualFundChart) -> some View {
        let scale = MutualFundChartScale(points: chart.points)
        let change = MutualFundFormat.change(chart, currency: review.product.currency, locale: locale)
        ToneBadge(text: change, tone: chart.change < .zero ? .negative : .positive)
        if let first = chart.points.first, let last = chart.points.last {
            LineChart(
                values: scale.values,
                range: scale.range,
                yLabels: scale.ticks.map { MutualFundFormat.axisValue($0, locale: locale) },
                startLabel: MutualFundFormat.axisDate(first.date, locale: locale),
                endLabel: MutualFundFormat.axisDate(last.date, locale: locale)
            )
            .accessibilityLabel(chartLabel(change: change))
            .accessibilityIdentifier(ChatElementIdentifier.mutualFundChart)
        } else {
            StatusCaption(text: String(ChatCopy.mutualFundChartFailed, locale: locale))
                .frame(minHeight: chartHeight)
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

    func chartLabel(change: String) -> String {
        String(
            format: String(ChatCopy.mutualFundChartLabel, locale: locale),
            locale: locale,
            String(review.period.title, locale: locale),
            change
        )
    }
}
