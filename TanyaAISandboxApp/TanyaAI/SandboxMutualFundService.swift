//
//  SandboxMutualFundService.swift
//  TanyaAISandboxApp
//
//  Created by Wendra on 2/12/26.
//

import Foundation
import TanyaAI

/// Service reksa dana dummy untuk `--mutual-fund-demo`: data fiktif, jeda tiruan per request. Sandbox tidak punya flow
/// unduh PDF atau halaman detail host, jadi kedua aksi host tidak melakukan apa pun.
@MainActor
final class SandboxMutualFundService: MutualFundService {
    func validate() async throws {
        try await wait()
        if SandboxOptions.current.isMutualFundInvalid {
            throw URLError(.userAuthenticationRequired)
        }
    }

    func riskProfile() async throws -> MutualFundRiskProfile {
        try await wait()
        if SandboxOptions.current.isMutualFundRiskFailing {
            throw URLError(.timedOut)
        }
        return SandboxMutualFundData.riskProfile
    }

    func products() async throws -> [MutualFundProduct] {
        try await wait()
        return SandboxMutualFundData.products
    }

    func detail(productID: String) async throws -> MutualFundDetail {
        try await wait()
        return SandboxMutualFundData.detail(productID: productID)
    }

    func chart(productID: String, period: MutualFundPeriod) async throws -> MutualFundChart {
        try await wait()
        return SandboxMutualFundData.chart(productID: productID, period: period)
    }

    func openDocument(_ document: MutualFundDocument) {}

    func openProductDetail(productID: String) {}

    private func wait() async throws {
        try await Task.sleep(nanoseconds: SandboxOptions.mutualFundNanoseconds)
    }
}
