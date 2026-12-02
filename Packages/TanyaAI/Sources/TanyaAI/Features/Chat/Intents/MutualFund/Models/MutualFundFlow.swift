//
//  MutualFundFlow.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Combine
import Foundation

/// Alur kartu reksa dana milik satu pesan bot: validasi, pilih produk, informasi produk, lalu pembelian dengan PIN.
/// Setiap perubahan `state` diteruskan ke `onChange` supaya table mengukur ulang baris kartu. Nominal yang diketik,
/// daftar rekening, dan syarat & ketentuan disimpan terpisah karena hanya diamati field atau sheet pemiliknya.
@MainActor
final class MutualFundFlow: ObservableObject {
    @Published private(set) var state = MutualFundState() {
        didSet {
            guard state != oldValue else { return }
            onChange(self, state)
        }
    }
    /// Angka nominal tanpa pemisah, mis. "88000000"; field menampilkannya terformat.
    @Published var amountDigits = String()
    /// Pilihan sumber dana di bottom sheet; nil = belum pernah dibuka.
    @Published var accountOptions: MutualFundLoad<[MutualFundAccount]>?
    /// Isi syarat & ketentuan (HTML) di bottom sheet; nil = belum pernah dibuka.
    @Published var terms: MutualFundLoad<String>?
    /// Detail yang sudah diterima, supaya kembali ke produk yang sama tidak meminta ulang.
    var details: [String: MutualFundDetail] = [:]
    /// Detail yang request-nya masih berjalan; produk yang sama tidak diminta dua kali.
    var loadingDetails: Set<String> = []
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
        await loadProducts()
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

    /// Nil = semua mata uang.
    func selectCurrency(_ currency: String?) {
        state.catalog.selectCurrency(currency)
    }

    func expandProducts() {
        state.catalog.expand()
    }

    func collapseProducts() {
        state.catalog.collapse()
    }

    /// "Batalkan" di langkah pertama mengakhiri form; di langkah lain tombol itu kembali satu langkah.
    func cancel() {
        guard state.outcome == nil, state.review == nil else { return }
        state.outcome = .cancelled
    }
}

// MARK: - Loading

private extension MutualFundFlow {
    func loadProducts() async {
        state.catalog.products = .loading
        do {
            state.catalog.products = .loaded(try await service.products())
        } catch {
            state.catalog.products = .failed
        }
    }
}
