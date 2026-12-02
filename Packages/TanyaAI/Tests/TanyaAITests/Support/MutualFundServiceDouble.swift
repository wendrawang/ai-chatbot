//
//  MutualFundServiceDouble.swift
//  TanyaAITests
//
//  Created by Wendra on 2/12/26.
//

import Foundation

@testable import TanyaAI

/// Service reksa dana tiruan: hasil tiap request bisa diganti, jeda per periode grafik meniru respons yang terlambat.
@MainActor
final class MutualFundServiceDouble: MutualFundService {
    var validationError: Error?
    var riskProfileResult: Result<MutualFundRiskProfile, Error> = .success(MutualFundRiskProfile(name: "Moderat"))
    var productsResult: Result<[MutualFundProduct], Error> = .success(MutualFundFixture.products)
    var detailResult: Result<MutualFundDetail, Error> = .success(MutualFundFixture.detail(productID: "alpha"))
    var chartResult: Result<MutualFundChart, Error> = .success(MutualFundFixture.chart)
    var chartDelays: [MutualFundPeriod: UInt64] = [:]
    /// Jawaban berurutan per periode; habis = `chartResult`.
    var chartReplies: [MutualFundPeriod: [MutualFundReply<MutualFundChart>]] = [:]
    /// Jawaban detail berurutan; habis = `detailResult`.
    var detailReplies: [MutualFundReply<MutualFundDetail>] = []
    /// Dipanggil sebelum `riskProfile()` selesai; untuk menahan profil risiko sampai daftar tampil.
    var beforeRiskProfile: (() async -> Void)?
    private(set) var calls: [String] = []
    private(set) var chartRequests: [MutualFundPeriod] = []
    private(set) var openedDocuments: [MutualFundDocument] = []
    private(set) var openedProductIDs: [String] = []

    func validate() async throws {
        calls.append("validate")
        if let validationError { throw validationError }
    }

    func riskProfile() async throws -> MutualFundRiskProfile {
        calls.append("riskProfile")
        await beforeRiskProfile?()
        return try riskProfileResult.get()
    }

    func products() async throws -> [MutualFundProduct] {
        calls.append("products")
        return try productsResult.get()
    }

    func detail(productID: String) async throws -> MutualFundDetail {
        calls.append("detail:\(productID)")
        guard !detailReplies.isEmpty else { return try detailResult.get() }
        let reply = detailReplies.removeFirst()
        try? await Task.sleep(nanoseconds: reply.delay)
        return try reply.result.get()
    }

    func chart(productID: String, period: MutualFundPeriod) async throws -> MutualFundChart {
        calls.append("chart:\(productID)")
        chartRequests.append(period)
        if let reply = chartReplies[period]?.first {
            chartReplies[period]?.removeFirst()
            try? await Task.sleep(nanoseconds: reply.delay)
            return try reply.result.get()
        }
        if let delay = chartDelays[period] {
            try? await Task.sleep(nanoseconds: delay)
        }
        return try chartResult.get()
    }

    func openDocument(_ document: MutualFundDocument) {
        openedDocuments.append(document)
    }

    func openProductDetail(productID: String) {
        openedProductIDs.append(productID)
    }
}
