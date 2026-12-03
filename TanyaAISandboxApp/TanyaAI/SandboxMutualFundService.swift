//
//  SandboxMutualFundService.swift
//  TanyaAISandboxApp
//
//  Created by Wendra on 2/12/26.
//

import Foundation
import TanyaAI

/// Service reksa dana dummy untuk `--mutual-fund-demo`: data fiktif, jeda tiruan per request, PIN tiruan sama dengan
/// Surat Referensi (`SandboxOptions.formPin`). Nominal di bawah minimum ditolak pemeriksaan sebelum PIN. Sandbox tidak
/// punya flow unduh PDF, tautan, atau bukti transaksi host, jadi aksi host itu tidak melakukan apa pun.
@MainActor
final class SandboxMutualFundService: MutualFundService {
    private let locale: Locale
    private let onError: (Error) -> Void

    init(locale: Locale, onError: @escaping (Error) -> Void) {
        self.locale = locale
        self.onError = onError
    }

    func validate() async throws {
        try await wait()
        if SandboxOptions.current.isMutualFundInvalid {
            throw URLError(.userAuthenticationRequired)
        }
    }

    func products() async throws -> [MutualFundProduct] {
        try await wait()
        return SandboxMutualFundData.products
    }

    func detail(productID: String) async throws -> MutualFundDetail {
        try await wait()
        return SandboxMutualFundData.detail(productID: productID)
    }

    func defaultAccount(currencyCode: String) async throws -> MutualFundAccount? {
        try await wait()
        return SandboxMutualFundData.accounts.first
    }

    func accounts(currencyCode: String) async throws -> [MutualFundAccount] {
        try await wait()
        return SandboxMutualFundData.accounts
    }

    func terms(productID: String) async throws -> String {
        try await wait()
        return SandboxMutualFundData.terms
    }

    func prepare(_ request: MutualFundPurchaseRequest) async throws {
        try await wait()
        let minimum = SandboxMutualFundData.detail(productID: request.productID).minimumPurchase
        guard request.amount >= Decimal(minimum) else {
            throw URLError(.cannotParseResponse)
        }
    }

    func submit(_ request: MutualFundPurchaseRequest, pin: String) async throws -> MutualFundReceipt {
        try await Task.sleep(nanoseconds: SandboxOptions.formVerifyNanoseconds)
        guard pin == SandboxOptions.formPin else {
            throw MutualFundSubmissionError.pinVerification(message: String(SandboxCopy.formPinWrong, locale: locale))
        }
        return MutualFundReceipt(successID: UUID().uuidString, transactionDate: Date())
    }

    func presentError(_ error: Error) {
        onError(error)
    }

    func openDocument(_ document: MutualFundDocument) {}

    func openLink(_ url: URL) {}

    func openTransactionReceipt(successID: String) {}

    private func wait() async throws {
        try await Task.sleep(nanoseconds: SandboxOptions.mutualFundNanoseconds)
    }
}
