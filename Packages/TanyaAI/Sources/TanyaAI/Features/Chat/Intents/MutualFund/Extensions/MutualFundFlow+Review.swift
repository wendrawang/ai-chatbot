//
//  MutualFundFlow+Review.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

/// Langkah informasi produk. Detail yang tiba setelah nasabah berganti produk tetap disimpan di cache, tetapi tidak
/// menimpa yang sedang tampil; produk yang request-nya masih berjalan tidak diminta lagi.
extension MutualFundFlow {
    func choose(_ product: MutualFundProduct) {
        guard state.stage == .ready, state.outcome == nil, state.review == nil else { return }
        update {
            $0.review = MutualFundReview(
                product: product,
                detail: details[product.id].map(MutualFundLoad.loaded) ?? .loading
            )
        }
        Task { await loadDetail(productID: product.id) }
    }

    /// "Batalkan" di langkah informasi produk: kembali ke daftar dengan pilihan sebelumnya.
    func backToCatalog() {
        guard state.purchase == nil else { return }
        update { $0.review = nil }
    }

    func retryDetail() {
        guard let review = state.review, review.detail == .failed else { return }
        update { $0.review?.detail = .loading }
        Task { await loadDetail(productID: review.product.id) }
    }

    /// "Konfirmasi" di langkah informasi produk: masuk ke langkah pembelian dan mengambil rekening bawaan.
    func confirmProduct() {
        guard let review = state.review, let detail = review.detail.value, state.purchase == nil else { return }
        amount = nil
        preparedRequest = nil
        startPurchaseSession()
        update { $0.purchase = MutualFundPurchase(product: review.product, detail: detail) }
        Task { await loadDefaultAccount() }
    }

    func openDocument(_ document: MutualFundDocument) {
        service.openDocument(document)
    }
}

// MARK: - Loading

private extension MutualFundFlow {
    func loadDetail(productID: String) async {
        if let detail = details[productID] {
            return showDetail(.loaded(detail), productID: productID)
        }
        guard loadingDetails.insert(productID).inserted else { return }
        defer { loadingDetails.remove(productID) }
        do {
            let detail = try await service.detail(productID: productID)
            details[productID] = detail
            showDetail(.loaded(detail), productID: productID)
        } catch {
            showDetail(.failed, productID: productID)
        }
    }

    func showDetail(_ detail: MutualFundLoad<MutualFundDetail>, productID: String) {
        guard state.review?.product.id == productID else { return }
        update { $0.review?.detail = detail }
    }

    func loadDefaultAccount() async {
        guard let currencyCode = state.purchase?.product.currency else { return }
        let purchaseID = purchaseID
        let account = try? await service.defaultAccount(currencyCode: currencyCode)
        guard purchaseID != nil, self.purchaseID == purchaseID, state.purchase?.account == .loading else { return }
        update { $0.purchase?.account = .loaded(account ?? nil) }
    }
}
