//
//  MutualFundFlowTests.swift
//  TanyaAITests
//
//  Created by Wendra on 2/12/26.
//

import Foundation
import Testing

@testable import TanyaAI

/// Validasi lebih dulu; profil risiko dan daftar paralel tanpa saling menahan; setiap bagian punya coba lagi sendiri.
@MainActor
struct MutualFundFlowTests {
    @Test
    func failedValidationHidesTheCardWithoutOtherRequests() async {
        let service = MutualFundServiceDouble()
        service.validationError = URLError(.badServerResponse)
        let flow = MutualFundFlow(service: service)
        await flow.start()

        #expect(flow.state.stage == .hidden)
        #expect(service.calls == ["validate"])
    }

    @Test
    func validationComesBeforeRiskProfileAndProducts() async {
        let service = MutualFundServiceDouble()
        let flow = MutualFundFlow(service: service)
        await flow.start()

        #expect(flow.state.stage == .ready)
        #expect(service.calls.first == "validate")
        #expect(Set(service.calls.dropFirst()) == ["riskProfile", "products"])
        #expect(flow.state.riskProfile == .loaded(MutualFundRiskProfile(name: "Moderat")))
        #expect(flow.state.catalog.products == .loaded(MutualFundFixture.products))
    }

    @Test
    func productsDoNotWaitForTheRiskProfile() async {
        let service = MutualFundServiceDouble()
        let flow = MutualFundFlow(service: service)
        var isRiskProfileReleased = false
        service.beforeRiskProfile = {
            while !isRiskProfileReleased {
                try? await Task.sleep(nanoseconds: 10_000_000)
            }
        }
        let start = Task { await flow.start() }

        await waitUntil { flow.state.catalog.products.value != nil }
        #expect(flow.state.riskProfile == .loading)
        isRiskProfileReleased = true
        await start.value
        #expect(flow.state.riskProfile.value != nil)
    }

    @Test
    func failedPartsRetryIndependently() async {
        let service = MutualFundServiceDouble()
        service.riskProfileResult = .failure(URLError(.timedOut))
        service.productsResult = .failure(URLError(.timedOut))
        let flow = MutualFundFlow(service: service)
        await flow.start()
        #expect(flow.state.riskProfile == .failed)
        #expect(flow.state.catalog.products == .failed)

        service.productsResult = .success(MutualFundFixture.products)
        flow.retryProducts()
        await waitUntil { flow.state.catalog.products.value != nil }
        #expect(flow.state.riskProfile == .failed)
        #expect(service.calls.filter { $0 == "riskProfile" }.count == 1)
    }

    @Test
    func choosingAProductLoadsDetailAndChartAndClosesTheFilter() async throws {
        let fixture = await readyFlow()
        let flow = fixture.flow
        let service = fixture.service
        flow.toggleFilterPanel()
        let product = try #require(MutualFundFixture.products.first)
        flow.choose(product)

        #expect(flow.state.step == .productDetail)
        #expect(!flow.state.catalog.isFilterOpen)
        await waitUntil { flow.state.review?.detail.value != nil && flow.state.review?.chart.value != nil }
        #expect(service.calls.contains("detail:alpha"))
        #expect(service.chartRequests == [MutualFundPeriod.initial])
    }

    @Test
    func lateChartOfAnEarlierPeriodDoesNotReplaceTheCurrentOne() async throws {
        let fixture = await readyFlow()
        let flow = fixture.flow
        let service = fixture.service
        service.chartDelays[.oneYear] = 200_000_000
        flow.choose(try #require(MutualFundFixture.products.first))
        flow.select(MutualFundPeriod.oneMonth)
        let monthChart = MutualFundChart(points: [], axisLabels: [], lineColor: "#EA2F2A", gradientColors: [])
        service.chartResult = .success(monthChart)

        await waitUntil { flow.state.review?.chart == .loaded(monthChart) }
        await waitUntil { service.chartRequests.count == 2 && flow.charts.count == 2 }
        #expect(flow.state.review?.period == .oneMonth)
        #expect(flow.state.review?.chart == .loaded(monthChart))
    }

    @Test
    func returningToAProductOrPeriodUsesTheCache() async throws {
        let fixture = await readyFlow()
        let flow = fixture.flow
        let service = fixture.service
        let product = try #require(MutualFundFixture.products.first)
        flow.choose(product)
        await waitUntil { flow.state.review?.detail.value != nil && flow.state.review?.chart.value != nil }
        flow.changeProduct()
        #expect(flow.state.step == .chooseProduct)

        flow.choose(product)
        #expect(flow.state.review?.detail.value != nil)
        #expect(flow.state.review?.chart.value != nil)
        try await Task.sleep(nanoseconds: 50_000_000)
        #expect(service.calls.filter { $0 == "detail:alpha" }.count == 1)
        #expect(service.chartRequests.count == 1)
    }

    /// Kembali ke periode yang request-nya masih berjalan tidak mengirim request kedua; gagalnya request itu bisa
    /// dicoba lagi sampai grafik tampil, bukan tertahan di loading.
    @Test
    func periodInFlightIsRequestedOnceAndCanBeRetried() async throws {
        let fixture = await readyFlow()
        let flow = fixture.flow
        let service = fixture.service
        service.chartReplies[.oneYear] = [MutualFundReply(delay: 200_000_000, result: .failure(URLError(.timedOut)))]
        flow.choose(try #require(MutualFundFixture.products.first))
        flow.select(MutualFundPeriod.oneMonth)
        flow.select(MutualFundPeriod.oneYear)
        await waitUntil { flow.state.review?.chart == .failed }
        #expect(service.chartRequests.filter { $0 == .oneYear }.count == 1)

        flow.retryChart()
        await waitUntil { flow.state.review?.chart.value != nil }
    }

    /// Memilih ulang produk yang detailnya masih dimuat tidak mengirim request kedua; gagalnya bisa dicoba lagi.
    @Test
    func productInFlightIsRequestedOnceAndCanBeRetried() async throws {
        let fixture = await readyFlow()
        let flow = fixture.flow
        let service = fixture.service
        service.detailReplies = [MutualFundReply(delay: 200_000_000, result: .failure(URLError(.timedOut)))]
        let product = try #require(MutualFundFixture.products.first)
        flow.choose(product)
        flow.changeProduct()
        flow.choose(product)
        await waitUntil { flow.state.review?.detail == .failed }
        #expect(service.calls.filter { $0 == "detail:alpha" }.count == 1)

        flow.retryDetail()
        await waitUntil { flow.state.review?.detail.value != nil }
    }

    @Test
    func failedDetailRetriesWithoutReloadingTheChart() async throws {
        let fixture = await readyFlow()
        let flow = fixture.flow
        let service = fixture.service
        service.detailResult = .failure(URLError(.timedOut))
        flow.choose(try #require(MutualFundFixture.products.first))
        await waitUntil { flow.state.review?.detail == .failed }

        service.detailResult = .success(MutualFundFixture.detail(productID: "alpha"))
        flow.retryDetail()
        await waitUntil { flow.state.review?.detail.value != nil }
        #expect(service.chartRequests.count == 1)
    }

    @Test
    func hostActionsAndComingSoon() async throws {
        let fixture = await readyFlow()
        let flow = fixture.flow
        let service = fixture.service
        flow.choose(try #require(MutualFundFixture.products.first))
        let document = try #require(MutualFundFixture.detail(productID: "alpha").documents.first)
        flow.openDocument(document)
        flow.openProductDetail()
        flow.continuePurchase()

        #expect(service.openedDocuments == [document])
        #expect(service.openedProductIDs == ["alpha"])
        #expect(flow.state.review?.isComingSoonShown == true)
    }

    @Test
    func everyStateChangeIsReported() async {
        var reported: [MutualFundState] = []
        let flow = MutualFundFlow(service: MutualFundServiceDouble()) { _, state in reported.append(state) }
        await flow.start()
        flow.toggleFilterPanel()

        #expect(reported.last == flow.state)
        #expect(reported.contains { $0.stage == .ready })
    }
}

// MARK: - Helpers

private extension MutualFundFlowTests {
    func readyFlow() async -> MutualFundFlowFixture {
        let service = MutualFundServiceDouble()
        let flow = MutualFundFlow(service: service)
        await flow.start()
        return MutualFundFlowFixture(flow: flow, service: service)
    }
}
