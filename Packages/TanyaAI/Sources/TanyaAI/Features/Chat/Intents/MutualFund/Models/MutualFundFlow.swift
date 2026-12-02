//
//  MutualFundFlow.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Combine
import Foundation

/// Alur kartu reksa dana milik satu pesan bot. Validasi lebih dulu; setelah lolos, profil risiko dan daftar produk
/// diambil paralel. Setiap perubahan `state` diteruskan ke `onChange` supaya table mengukur ulang baris kartu.
@MainActor
final class MutualFundFlow: ObservableObject {
    @Published private(set) var state = MutualFundState() {
        didSet {
            guard state != oldValue else { return }
            onChange(self, state)
        }
    }
    /// Detail dan grafik yang sudah diterima, supaya kembali ke produk atau periode yang sama tidak meminta ulang.
    var details: [String: MutualFundDetail] = [:]
    var charts: [MutualFundChartKey: MutualFundChart] = [:]
    /// Request detail dan grafik yang masih berjalan; produk atau periode yang sama tidak diminta dua kali.
    var loadingDetails: Set<String> = []
    var loadingCharts: Set<MutualFundChartKey> = []
    let service: any MutualFundService
    private let onChange: (MutualFundFlow, MutualFundState) -> Void
    private var isStarted = false

    init(
        service: any MutualFundService,
        onChange: @escaping (MutualFundFlow, MutualFundState) -> Void = { _, _ in }
    ) {
        self.service = service
        self.onChange = onChange
    }

    /// Sekali per kartu. Validasi gagal = kartu disembunyikan tanpa request lain.
    func start() async {
        guard !isStarted else { return }
        isStarted = true
        do {
            try await service.validate()
        } catch {
            state.stage = .hidden
            return
        }
        state.stage = .ready
        async let riskProfile: Void = loadRiskProfile()
        async let products: Void = loadProducts()
        _ = await (riskProfile, products)
    }

    func retryRiskProfile() {
        guard state.riskProfile == .failed else { return }
        Task { await loadRiskProfile() }
    }

    func retryProducts() {
        guard state.catalog.products == .failed else { return }
        Task { await loadProducts() }
    }

    /// Mengubah state dari extension di file lain; `state` sendiri tetap hanya-baca di luar kelas ini.
    func update(_ change: (inout MutualFundState) -> Void) {
        change(&state)
    }
}

// MARK: - Catalog

extension MutualFundFlow {
    func select(_ category: MutualFundCategory) {
        state.catalog.select(category)
    }

    func sort(by sort: MutualFundSort) {
        state.catalog.sort = sort
    }

    func toggleManager(_ manager: String) {
        state.catalog.toggleManager(manager)
    }

    /// Nil = semua mata uang.
    func selectCurrency(_ currency: String?) {
        state.catalog.selectCurrency(currency)
    }

    func toggleFilterPanel() {
        state.catalog.isFilterOpen.toggle()
    }

    func expandProducts() {
        state.catalog.expand()
    }
}

// MARK: - Loading

private extension MutualFundFlow {
    func loadRiskProfile() async {
        state.riskProfile = .loading
        do {
            state.riskProfile = .loaded(try await service.riskProfile())
        } catch {
            state.riskProfile = .failed
        }
    }

    func loadProducts() async {
        state.catalog.products = .loading
        do {
            state.catalog.products = .loaded(try await service.products())
        } catch {
            state.catalog.products = .failed
        }
    }
}
