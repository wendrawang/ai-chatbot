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
        dropDocumentDownload()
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
        dropDocumentDownload()
        state.purchase = MutualFundPurchase(product: review.product, detail: detail)
    }

    /// Unduhan dokumen yang masih berjalan tidak berlaku lagi (langkah ditinggalkan, atau pesan kartu selesai lewat
    /// stream/history): hasilnya diabaikan dan tombol dokumen tidak lagi tertahan. Tidak ada unduhan = tidak ada
    /// perubahan yang diumumkan ke tampilan.
    func dropDocumentDownload() {
        guard documentRequestID != nil else { return }
        documentRequestID = nil
        downloadingDocumentID = nil
    }

    /// Salinan lokal `document` milik produk yang sedang tampil untuk QuickLook: yang sudah pernah diunduh langsung
    /// dipakai, selain itu host mengunduhnya dulu. Nil = sedang mengunduh dokumen lain, gagal (error ditampilkan host),
    /// atau nasabah sudah meninggalkan langkah ini, kartu dibuang, atau halaman ditutup selama mengunduh.
    func openDocument(_ document: MutualFundDocument) async -> URL? {
        guard let productID = state.review?.product.id, state.purchase == nil,
            let folder = onDocumentFolder()
        else { return nil }
        let key = MutualFundDocumentKey(productID: productID, documentID: document.id)
        if let file = documentFiles[key] { return file }
        guard downloadingDocumentID == nil else { return nil }
        let requestID = UUID()
        documentRequestID = requestID
        downloadingDocumentID = document.id
        defer { finishDocumentDownload(requestID) }
        do {
            let data = try await service.download(document)
            guard didKeepDocumentDownload(requestID) else { return nil }
            let file = try await saveDocument(data, as: document.fileName, into: folder)
            guard onDocumentFolder() != nil else {
                discardDocuments(in: folder)
                return nil
            }
            documentFiles[key] = file
            return didKeepDocumentDownload(requestID) ? file : nil
        } catch {
            guard didKeepDocumentDownload(requestID) else { return nil }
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
    func saveDocument(_ data: Data, as fileName: String, into folder: URL) async throws -> URL {
        try await Task.detached(priority: .userInitiated) {
            try FileManager.default.saveMutualFundDocument(data, named: fileName, into: folder)
        }.value
    }

    /// True = unduhan `requestID` masih milik langkah informasi produk yang tampil, di kartu dan halaman yang masih
    /// ada.
    func didKeepDocumentDownload(_ requestID: UUID) -> Bool {
        documentRequestID == requestID && !isDetached && onDocumentFolder() != nil
    }

    func finishDocumentDownload(_ requestID: UUID) {
        guard documentRequestID == requestID else { return }
        dropDocumentDownload()
    }

    /// Halaman ditutup selama salinan ditulis: bridge mungkin sudah menghapus `folder` sebelum penulisan membuatnya
    /// lagi, jadi folder dihapus sekali lagi setelah penulisan selesai.
    func discardDocuments(in folder: URL) {
        Task.detached(priority: .utility) {
            try? FileManager.default.removeItem(at: folder)
        }
    }
}
