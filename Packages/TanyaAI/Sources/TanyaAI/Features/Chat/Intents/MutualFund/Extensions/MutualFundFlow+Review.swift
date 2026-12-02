//
//  MutualFundFlow+Review.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

/// Langkah detail produk: detail dan grafik diambil paralel. Respons yang tiba setelah nasabah berganti produk atau
/// periode tetap disimpan di cache, tetapi tidak menimpa yang sedang tampil.
extension MutualFundFlow {
    func choose(_ product: MutualFundProduct) {
        guard state.stage == .ready, state.review == nil else { return }
        let period = MutualFundPeriod.initial
        update {
            $0.catalog.isFilterOpen = false
            $0.review = MutualFundReview(
                product: product,
                detail: details[product.id].map(MutualFundLoad.loaded) ?? .loading,
                period: period,
                chart: cachedChart(productID: product.id, period: period)
            )
        }
        Task {
            async let detail: Void = loadDetail(productID: product.id)
            async let chart: Void = loadChart(productID: product.id, period: period)
            _ = await (detail, chart)
        }
    }

    /// Kembali ke daftar dengan jenis, filter, dan "Lihat semua" seperti sebelumnya.
    func changeProduct() {
        update { $0.review = nil }
    }

    func select(_ period: MutualFundPeriod) {
        guard let review = state.review, review.period != period else { return }
        let productID = review.product.id
        update {
            $0.review?.period = period
            $0.review?.chart = cachedChart(productID: productID, period: period)
        }
        Task { await loadChart(productID: productID, period: period) }
    }

    func retryDetail() {
        guard let review = state.review, review.detail == .failed else { return }
        update { $0.review?.detail = .loading }
        Task { await loadDetail(productID: review.product.id) }
    }

    func retryChart() {
        guard let review = state.review, review.chart == .failed else { return }
        update { $0.review?.chart = .loading }
        Task { await loadChart(productID: review.product.id, period: review.period) }
    }

    /// Langkah 3 belum ada; sementara cukup teks segera hadir.
    func continuePurchase() {
        update { $0.review?.isComingSoonShown = true }
    }

    func openDocument(_ document: MutualFundDocument) {
        service.openDocument(document)
    }

    func openProductDetail() {
        guard let productID = state.review?.product.id else { return }
        service.openProductDetail(productID: productID)
    }
}

// MARK: - Loading

private extension MutualFundFlow {
    func cachedChart(productID: String, period: MutualFundPeriod) -> MutualFundLoad<MutualFundChart> {
        let key = MutualFundChartKey(productID: productID, period: period)
        return charts[key].map(MutualFundLoad.loaded) ?? .loading
    }

    func loadDetail(productID: String) async {
        guard details[productID] == nil else { return }
        do {
            let detail = try await service.detail(productID: productID)
            details[productID] = detail
            guard state.review?.product.id == productID else { return }
            update { $0.review?.detail = .loaded(detail) }
        } catch {
            guard state.review?.product.id == productID else { return }
            update { $0.review?.detail = .failed }
        }
    }

    func loadChart(productID: String, period: MutualFundPeriod) async {
        let key = MutualFundChartKey(productID: productID, period: period)
        guard charts[key] == nil else { return }
        do {
            let chart = try await service.chart(productID: productID, period: period)
            charts[key] = chart
            guard isShowing(key) else { return }
            update { $0.review?.chart = .loaded(chart) }
        } catch {
            guard isShowing(key) else { return }
            update { $0.review?.chart = .failed }
        }
    }

    func isShowing(_ key: MutualFundChartKey) -> Bool {
        state.review?.product.id == key.productID && state.review?.period == key.period
    }
}
