//
//  MutualFundFlow+Review.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Langkah informasi produk. Detail yang tiba setelah nasabah berganti produk tetap disimpan di cache, tetapi tidak
/// menimpa yang sedang tampil; produk yang request-nya masih berjalan tidak diminta lagi.
extension MutualFundFlow {
    func choose(_ product: MutualFundProduct) {
        guard state.stage == .ready, state.outcome == nil, state.review == nil else { return }
        state.review = MutualFundReview(
            product: product,
            detail: details[product.id].map { .loaded($0.detail) } ?? .loading
        )
        Task { await loadDetail(productID: product.id) }
    }

    /// "Batalkan" di langkah informasi produk: kembali ke daftar dengan pilihan sebelumnya.
    func backToCatalog() {
        guard state.purchase == nil else { return }
        state.review = nil
    }

    func retryDetail() {
        guard let review = state.review, review.detail == .failed else { return }
        state.review?.detail = .loading
        Task { await loadDetail(productID: review.product.id) }
    }

    /// "Konfirmasi" di langkah informasi produk: masuk ke langkah pembelian dengan sumber dana kosong.
    func confirmProduct() {
        guard let review = state.review, let detail = review.detail.value, state.purchase == nil else { return }
        amount = nil
        preparedPurchase = nil
        clearPurchaseSession()
        state.purchase = MutualFundPurchase(product: review.product, detail: detail)
    }

    /// Salinan lokal `document` untuk QuickLook: yang sudah pernah diunduh langsung dipakai, selain itu host
    /// mengunduhnya dulu. Nil = sedang mengunduh dokumen lain, gagal (error ditampilkan host), atau kartu sudah
    /// dibuang selama mengunduh.
    func openDocument(_ document: MutualFundDocument) async -> URL? {
        if let file = documentFiles[document.id] { return file }
        guard downloadingDocumentID == nil else { return nil }
        downloadingDocumentID = document.id
        defer { downloadingDocumentID = nil }
        do {
            let data = try await service.download(document)
            guard !isDetached else { return nil }
            let file = try await saveDocument(data, as: document.fileName)
            documentFiles[document.id] = file
            return file
        } catch {
            guard !isDetached else { return nil }
            service.presentError(error)
            return nil
        }
    }
}

// MARK: - Loading

private extension MutualFundFlow {
    func loadDetail(productID: String) async {
        if let response = details[productID] {
            return showDetail(.loaded(response.detail), productID: productID)
        }
        guard loadingDetails.insert(productID).inserted else { return }
        defer { loadingDetails.remove(productID) }
        do {
            let response = try await service.detail(productID: productID)
            details[productID] = response
            showDetail(.loaded(response.detail), productID: productID)
        } catch {
            showDetail(.failed, productID: productID)
        }
    }

    func showDetail(_ detail: IntentLoad<MutualFundDetail>, productID: String) {
        guard state.review?.product.id == productID else { return }
        state.review?.detail = detail
    }

    /// Ditulis di luar main thread supaya PDF besar tidak menahan UI.
    func saveDocument(_ data: Data, as fileName: String) async throws -> URL {
        let folder = documentFolder
        return try await Task.detached(priority: .userInitiated) {
            try FileManager.default.saveMutualFundDocument(data, named: fileName, into: folder)
        }.value
    }
}
