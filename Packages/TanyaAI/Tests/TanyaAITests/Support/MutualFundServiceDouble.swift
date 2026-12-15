//
//  MutualFundServiceDouble.swift
//  TanyaAITests
//
//  Created by Wendra on 2/12/26.
//

import Foundation

@testable import TanyaAI

/// Service reksa dana tiruan: hasil tiap request bisa diganti dan setiap panggilan dicatat. Nilai PIN tidak disimpan.
@MainActor
final class MutualFundServiceDouble: MutualFundService {
    var validationError: Error?
    var productsResult: Result<[MutualFundProduct], Error> = .success(MutualFundFixture.products)
    var detailResult: Result<MutualFundDetail, Error> = .success(MutualFundFixture.detail(productID: "alpha"))
    /// Jawaban detail berurutan; habis = `detailResult`.
    var detailReplies: [MutualFundReply<MutualFundDetail>] = []
    var accountsResult: Result<[MutualFundAccount], Error> = .success(MutualFundFixture.accounts)
    /// Jawaban daftar rekening berurutan; habis = `accountsResult`.
    var accountsReplies: [MutualFundReply<[MutualFundAccount]>] = []
    var termsResult: Result<String, Error> = .success(MutualFundFixture.terms)
    /// Jawaban S&K berurutan; habis = `termsResult`.
    var termsReplies: [MutualFundReply<String>] = []
    var prepareError: Error?
    /// Teks konfirmasi yang dikembalikan `prepare`; nil = tanpa konfirmasi, validasi langsung berjalan.
    var prepareConfirmation: String?
    var validationPurchaseError: Error?
    /// Dipanggil saat `validatePurchase` menunggu host, untuk memeriksa kartu selama validasi.
    var beforeValidatePurchase: (() async -> Void)?
    /// Dipanggil saat `prepare` menunggu host, untuk meniru perubahan form atau percakapan selama pemeriksaan.
    var beforePrepare: (() async -> Void)?
    var submitResult: Result<MutualFundReceipt, Error> = .success(MutualFundFixture.receipt)
    /// Dipanggil sebelum `submit` menjawab, untuk meniru perubahan percakapan saat request berjalan.
    var beforeSubmit: (() async -> Void)?
    var downloadResult: Result<Data, Error> = .success(MutualFundFixture.documentData)
    /// Dipanggil sekali saat `download` berikutnya menunggu host, untuk memeriksa kartu selama dokumen diunduh.
    /// Dikosongkan sebelum dipanggil, jadi closure yang menangkap fixture tidak menahan service (retain cycle) setelah
    /// test selesai, dan unduhan di dalam closure tidak memanggilnya lagi.
    var beforeDownload: (() async -> Void)?
    private(set) var calls: [String] = []
    private(set) var preparedRequests: [MutualFundPurchaseRequest] = []
    private(set) var submittedRequests: [MutualFundPurchaseRequest] = []
    /// Produk asal data detail yang diterima setiap `prepare`.
    private(set) var preparedDetails: [String] = []
    /// Rekening asal data rekening yang diterima setiap `prepare`.
    private(set) var preparedAccounts: [String] = []
    /// Nomor S&K (urutan panggilan `terms()`) yang diterima setiap `prepare`.
    private(set) var preparedTerms: [Int] = []
    private var termsCount = 0
    /// Nomor hasil pemeriksaan yang diterima setiap `validatePurchase`.
    private(set) var validatedPreparations: [Int] = []
    /// Nomor hasil pemeriksaan yang diterima setiap `submit`; hasil validasi = nomor pemeriksaan + 100.
    private(set) var submittedPreparations: [Int] = []
    private(set) var presentedErrorCount = 0
    private(set) var downloadedDocuments: [MutualFundDocument] = []
    private(set) var openedLinks: [URL] = []
    private(set) var openedReceipts: [String] = []

    func validate() async throws {
        calls.append("validate")
        if let validationError { throw validationError }
    }

    func products() async throws -> [MutualFundProduct] {
        calls.append("products")
        return try productsResult.get()
    }

    func detail(productID: String) async throws -> MutualFundDetailResponse {
        calls.append("detail:\(productID)")
        let context = MutualFundDetailContextDouble(productID: productID)
        guard !detailReplies.isEmpty else {
            return MutualFundDetailResponse(detail: try detailResult.get(), context: context)
        }
        let reply = detailReplies.removeFirst()
        try? await Task.sleep(nanoseconds: reply.delay)
        return MutualFundDetailResponse(detail: try reply.result.get(), context: context)
    }

    func accounts(currencyCode: String) async throws -> [MutualFundAccountResponse] {
        calls.append("accounts:\(currencyCode)")
        guard !accountsReplies.isEmpty else { return try responses(accountsResult.get()) }
        let reply = accountsReplies.removeFirst()
        try? await Task.sleep(nanoseconds: reply.delay)
        return try responses(reply.result.get())
    }

    func terms() async throws -> MutualFundTermsResponse {
        calls.append("terms")
        termsCount += 1
        let context = MutualFundTermsContextDouble(number: termsCount)
        guard !termsReplies.isEmpty else {
            return MutualFundTermsResponse(html: try termsResult.get(), context: context)
        }
        let reply = termsReplies.removeFirst()
        try? await Task.sleep(nanoseconds: reply.delay)
        return MutualFundTermsResponse(html: try reply.result.get(), context: context)
    }

    func prepare(
        _ request: MutualFundPurchaseRequest,
        detail: any MutualFundDetailContext,
        account: any MutualFundAccountContext,
        terms: any MutualFundTermsContext
    ) async throws -> MutualFundPreparationResponse {
        preparedRequests.append(request)
        preparedDetails.append((detail as? MutualFundDetailContextDouble)?.productID ?? String())
        preparedAccounts.append((account as? MutualFundAccountContextDouble)?.accountID ?? String())
        preparedTerms.append((terms as? MutualFundTermsContextDouble)?.number ?? .zero)
        let preparation = MutualFundPreparationDouble(number: preparedRequests.count)
        await beforePrepare?()
        if let prepareError { throw prepareError }
        return MutualFundPreparationResponse(confirmation: prepareConfirmation, preparation: preparation)
    }

    func validatePurchase(
        _ request: MutualFundPurchaseRequest,
        preparation: any MutualFundPreparation
    ) async throws -> any MutualFundPreparation {
        calls.append("validatePurchase")
        let number = (preparation as? MutualFundPreparationDouble)?.number ?? .zero
        validatedPreparations.append(number)
        await beforeValidatePurchase?()
        if let validationPurchaseError { throw validationPurchaseError }
        return MutualFundPreparationDouble(number: number + 100)
    }

    func submit(
        _ request: MutualFundPurchaseRequest,
        preparation: any MutualFundPreparation,
        pin: String
    ) async throws -> MutualFundReceipt {
        submittedRequests.append(request)
        submittedPreparations.append((preparation as? MutualFundPreparationDouble)?.number ?? .zero)
        await beforeSubmit?()
        return try submitResult.get()
    }

    func presentError(_ error: Error) {
        presentedErrorCount += 1
    }

    func download(_ document: MutualFundDocument) async throws -> Data {
        downloadedDocuments.append(document)
        let hook = beforeDownload
        beforeDownload = nil
        await hook?()
        return try downloadResult.get()
    }

    func openLink(_ url: URL) {
        openedLinks.append(url)
    }

    func openTransactionReceipt(successID: String) {
        openedReceipts.append(successID)
    }
}

// MARK: - Helpers

private extension MutualFundServiceDouble {
    /// Tiap rekening membawa data host bertanda id-nya sendiri.
    func responses(_ accounts: [MutualFundAccount]) -> [MutualFundAccountResponse] {
        accounts.map {
            MutualFundAccountResponse(account: $0, context: MutualFundAccountContextDouble(accountID: $0.id))
        }
    }
}
