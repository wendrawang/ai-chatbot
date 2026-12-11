//
//  MutualFundFlowTests.swift
//  TanyaAITests
//
//  Created by Wendra on 2/12/26.
//

import Foundation
import Testing

@testable import TanyaAI

/// Validasi lebih dulu lalu daftar produk; detail per produk di-cache; "Batalkan" langkah pertama mengakhiri form.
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
    func validationComesBeforeProducts() async {
        let service = MutualFundServiceDouble()
        let flow = MutualFundFlow(service: service)
        await flow.start()

        #expect(flow.state.stage == .ready)
        #expect(service.calls == ["validate", "products"])
        #expect(flow.state.catalog.products == .loaded(MutualFundFixture.products))
    }

    @Test
    func failedProductsCanBeRetried() async {
        let service = MutualFundServiceDouble()
        service.productsResult = .failure(URLError(.timedOut))
        let flow = MutualFundFlow(service: service)
        await flow.start()
        #expect(flow.state.catalog.products == .failed)

        service.productsResult = .success(MutualFundFixture.products)
        flow.retryProducts()
        await waitUntil { flow.state.catalog.products.value != nil }
    }

    @Test
    func choosingAProductLoadsItsDetail() async throws {
        let fixture = await readyFlow()
        fixture.flow.choose(try #require(MutualFundFixture.products.first))

        #expect(fixture.flow.state.step == .productDetail)
        await waitUntil { fixture.flow.state.review?.detail.value != nil }
        #expect(fixture.service.calls.contains("detail:alpha"))
    }

    @Test
    func returningToAProductUsesTheCache() async throws {
        let fixture = await readyFlow()
        let flow = fixture.flow
        let product = try #require(MutualFundFixture.products.first)
        flow.choose(product)
        await waitUntil { flow.state.review?.detail.value != nil }
        flow.backToCatalog()
        #expect(flow.state.step == .chooseProduct)

        flow.choose(product)
        #expect(flow.state.review?.detail.value != nil)
        try await Task.sleep(nanoseconds: 50_000_000)
        #expect(fixture.service.calls.filter { $0 == "detail:alpha" }.count == 1)
    }

    /// Memilih ulang produk yang detailnya masih dimuat tidak mengirim request kedua; gagalnya bisa dicoba lagi.
    @Test
    func productInFlightIsRequestedOnceAndCanBeRetried() async throws {
        let fixture = await readyFlow()
        let flow = fixture.flow
        fixture.service.detailReplies = [MutualFundReply(delay: 200_000_000, result: .failure(URLError(.timedOut)))]
        let product = try #require(MutualFundFixture.products.first)
        flow.choose(product)
        flow.backToCatalog()
        flow.choose(product)
        await waitUntil { flow.state.review?.detail == .failed }
        #expect(fixture.service.calls.filter { $0 == "detail:alpha" }.count == 1)

        flow.retryDetail()
        await waitUntil { flow.state.review?.detail.value != nil }
    }

    @Test
    func cancelEndsTheFormOnlyFromTheFirstStep() async throws {
        let fixture = await readyFlow()
        let flow = fixture.flow
        flow.choose(try #require(MutualFundFixture.products.first))
        flow.cancel()
        #expect(flow.state.outcome == nil, "langkah 2 memakai backToCatalog")

        flow.backToCatalog()
        flow.cancel()
        #expect(flow.state.outcome == .cancelled)
        flow.choose(try #require(MutualFundFixture.products.first))
        #expect(flow.state.review == nil, "form yang dibatalkan tidak bisa dibuka lagi")
    }

    @Test
    func confirmWaitsForTheDetail() async throws {
        let fixture = await readyFlow()
        fixture.service.detailResult = .failure(URLError(.timedOut))
        fixture.flow.choose(try #require(MutualFundFixture.products.first))
        fixture.flow.confirmProduct()
        #expect(fixture.flow.state.purchase == nil)
        await waitUntil { fixture.flow.state.review?.detail == .failed }
        fixture.flow.confirmProduct()
        #expect(fixture.flow.state.purchase == nil)
    }

    @Test
    func documentsOpenInTheHost() async throws {
        let fixture = await readyFlow()
        let document = try #require(MutualFundFixture.detail(productID: "alpha").documents.first)
        fixture.flow.openDocument(document)

        #expect(fixture.service.openedDocuments == [document])
    }

    @Test
    func everyStateChangeIsReported() async {
        var reported: [MutualFundState] = []
        let flow = MutualFundFlow(service: MutualFundServiceDouble(), onChange: { _, state in reported.append(state) })
        await flow.start()
        flow.selectCurrency("USD")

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
