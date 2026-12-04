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
    var defaultAccountResult: Result<MutualFundAccount?, Error> = .success(MutualFundFixture.accounts.first)
    /// Jawaban rekening bawaan berurutan; habis = `defaultAccountResult`.
    var defaultAccountReplies: [MutualFundReply<MutualFundAccount?>] = []
    var accountsResult: Result<[MutualFundAccount], Error> = .success(MutualFundFixture.accounts)
    /// Jawaban daftar rekening berurutan; habis = `accountsResult`.
    var accountsReplies: [MutualFundReply<[MutualFundAccount]>] = []
    var termsResult: Result<String, Error> = .success(MutualFundFixture.terms)
    /// Jawaban S&K berurutan; habis = `termsResult`.
    var termsReplies: [MutualFundReply<String>] = []
    var prepareError: Error?
    /// Dipanggil saat `prepare` menunggu host, untuk meniru perubahan form atau percakapan selama pemeriksaan.
    var beforePrepare: (() async -> Void)?
    var submitResult: Result<MutualFundReceipt, Error> = .success(MutualFundFixture.receipt)
    /// Dipanggil sebelum `submit` menjawab, untuk meniru perubahan percakapan saat request berjalan.
    var beforeSubmit: (() async -> Void)?
    private(set) var calls: [String] = []
    private(set) var preparedRequests: [MutualFundPurchaseRequest] = []
    private(set) var submittedRequests: [MutualFundPurchaseRequest] = []
    private(set) var presentedErrorCount = 0
    private(set) var openedDocuments: [MutualFundDocument] = []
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

    func detail(productID: String) async throws -> MutualFundDetail {
        calls.append("detail:\(productID)")
        guard !detailReplies.isEmpty else { return try detailResult.get() }
        let reply = detailReplies.removeFirst()
        try? await Task.sleep(nanoseconds: reply.delay)
        return try reply.result.get()
    }

    func defaultAccount(currencyCode: String) async throws -> MutualFundAccount? {
        calls.append("defaultAccount:\(currencyCode)")
        guard !defaultAccountReplies.isEmpty else { return try defaultAccountResult.get() }
        let reply = defaultAccountReplies.removeFirst()
        try? await Task.sleep(nanoseconds: reply.delay)
        return try reply.result.get()
    }

    func accounts(currencyCode: String) async throws -> [MutualFundAccount] {
        calls.append("accounts:\(currencyCode)")
        guard !accountsReplies.isEmpty else { return try accountsResult.get() }
        let reply = accountsReplies.removeFirst()
        try? await Task.sleep(nanoseconds: reply.delay)
        return try reply.result.get()
    }

    func terms(productID: String) async throws -> String {
        calls.append("terms:\(productID)")
        guard !termsReplies.isEmpty else { return try termsResult.get() }
        let reply = termsReplies.removeFirst()
        try? await Task.sleep(nanoseconds: reply.delay)
        return try reply.result.get()
    }

    func prepare(_ request: MutualFundPurchaseRequest) async throws {
        preparedRequests.append(request)
        await beforePrepare?()
        if let prepareError { throw prepareError }
    }

    func submit(_ request: MutualFundPurchaseRequest, pin: String) async throws -> MutualFundReceipt {
        submittedRequests.append(request)
        await beforeSubmit?()
        return try submitResult.get()
    }

    func presentError(_ error: Error) {
        presentedErrorCount += 1
    }

    func openDocument(_ document: MutualFundDocument) {
        openedDocuments.append(document)
    }

    func openLink(_ url: URL) {
        openedLinks.append(url)
    }

    func openTransactionReceipt(successID: String) {
        openedReceipts.append(successID)
    }
}
