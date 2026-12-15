//
//  SandboxMutualFundService.swift
//  TanyaAISandboxApp
//
//  Created by Wendra on 2/12/26.
//

import Foundation
import TanyaAI

/// Service reksa dana dummy untuk `--mutual-fund-demo`: data fiktif, jeda tiruan per request, PIN tiruan sama dengan
/// Surat Referensi (`SandboxOptions.formPin`). Nominal di bawah minimum (dari data detail produk) ditolak pemeriksaan
/// sebelum PIN; pemeriksaan yang lolos selalu membawa konfirmasi, validasi selalu lolos, dan nomor referensi hasil
/// pemeriksaan menjadi `successID` setelah PIN. Unduhan
/// dokumen menghasilkan PDF berisi judulnya (`--mutual-fund-document-failure` = gagal). Sandbox tidak punya tautan atau
/// bukti transaksi host, jadi aksi host itu tidak melakukan apa pun.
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

    func detail(productID: String) async throws -> MutualFundDetailResponse {
        try await wait()
        let detail = SandboxMutualFundData.detail(productID: productID)
        let context = SandboxMutualFundDetailContext(minimumPurchase: detail.minimumPurchase)
        return MutualFundDetailResponse(detail: detail, context: context)
    }

    func accounts(currencyCode: String) async throws -> [MutualFundAccountResponse] {
        try await wait()
        return SandboxMutualFundData.accounts.map {
            MutualFundAccountResponse(account: $0, context: SandboxMutualFundAccountContext(sourceAccount: $0))
        }
    }

    func terms() async throws -> MutualFundTermsResponse {
        try await wait()
        let context = SandboxMutualFundTermsContext(termsID: SandboxMutualFundData.termsID)
        return MutualFundTermsResponse(html: SandboxMutualFundData.terms, context: context)
    }

    func prepare(
        _ request: MutualFundPurchaseRequest,
        detail: any MutualFundDetailContext,
        account: any MutualFundAccountContext,
        terms: any MutualFundTermsContext
    ) async throws -> MutualFundPreparationResponse {
        try await wait()
        guard let detail = detail as? SandboxMutualFundDetailContext, request.amount >= Decimal(detail.minimumPurchase),
            let account = account as? SandboxMutualFundAccountContext,
            let terms = terms as? SandboxMutualFundTermsContext
        else {
            throw URLError(.cannotParseResponse)
        }
        let preparation = SandboxMutualFundPreparation(referenceID: UUID().uuidString, account: account, terms: terms)
        return MutualFundPreparationResponse(confirmation: SandboxMutualFundData.confirmation, preparation: preparation)
    }

    func validatePurchase(
        _ request: MutualFundPurchaseRequest,
        preparation: any MutualFundPreparation
    ) async throws -> any MutualFundPreparation {
        try await wait()
        return preparation
    }

    func submit(
        _ request: MutualFundPurchaseRequest,
        preparation: any MutualFundPreparation,
        pin: String
    ) async throws -> MutualFundReceipt {
        try await Task.sleep(nanoseconds: SandboxOptions.formVerifyNanoseconds)
        guard let preparation = preparation as? SandboxMutualFundPreparation else {
            throw MutualFundSubmissionError.acknowledgement(message: nil)
        }
        guard pin == SandboxOptions.formPin else {
            throw MutualFundSubmissionError.pinVerification(message: String(SandboxCopy.formPinWrong, locale: locale))
        }
        return MutualFundReceipt(successID: preparation.referenceID, transactionDate: Date())
    }

    func presentError(_ error: Error) {
        onError(error)
    }

    func download(_ document: MutualFundDocument) async throws -> Data {
        try await Task.sleep(nanoseconds: SandboxOptions.mutualFundDocumentNanoseconds)
        if SandboxOptions.current.isMutualFundDocumentFailing {
            throw URLError(.timedOut)
        }
        return SandboxDocumentPDF.data(title: document.title)
    }

    func openLink(_ url: URL) {}

    func openTransactionReceipt(successID: String) {}

    private func wait() async throws {
        try await Task.sleep(nanoseconds: SandboxOptions.mutualFundNanoseconds)
    }
}
