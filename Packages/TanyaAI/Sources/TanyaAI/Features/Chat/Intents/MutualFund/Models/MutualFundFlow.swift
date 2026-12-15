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
    @Published var state = MutualFundState() {
        didSet {
            guard state != oldValue else { return }
            onChange(self, state)
        }
    }
    /// Nominal pembelian dari `AmountField`; nil = belum diisi. Berubah = pemeriksaan host sebelumnya tidak berlaku
    /// lagi.
    @Published var amount: Decimal? {
        didSet {
            guard amount != oldValue else { return }
            preparedPurchase = nil
        }
    }
    /// Pilihan sumber dana di bottom sheet; nil = belum pernah dibuka.
    @Published var accountOptions: IntentLoad<[MutualFundAccount]>?
    /// Isi syarat & ketentuan (HTML) di bottom sheet; nil = belum pernah dibuka.
    @Published var terms: IntentLoad<String>?
    /// Dokumen produk yang sedang diunduh host; nil = tidak ada. Selama ini tombol dokumen lain nonaktif.
    @Published var downloadingDocumentID: String?
    /// Penanda unduhan dokumen terakhir; dikosongkan saat nasabah meninggalkan langkah informasi produk, jadi hasil
    /// unduhan lama tidak membuka QuickLook atau error di langkah lain.
    var documentRequestID: UUID?
    /// Salinan lokal dokumen yang sudah diunduh, per produk dan dokumen; dibuka lagi tanpa mengunduh ulang.
    var documentFiles: [MutualFundDocumentKey: URL] = [:]
    /// Data host per rekening (`id`) dari daftar sumber dana terakhir; milik rekening terpilih diteruskan ke `prepare`.
    var accountContexts: [String: any MutualFundAccountContext] = [:]
    /// Data host dari S&K yang terakhir dimuat; diteruskan ke `prepare` setelah nasabah menyetujuinya.
    var termsContext: (any MutualFundTermsContext)?
    /// Detail yang sudah diterima beserta data host-nya, supaya kembali ke produk yang sama tidak meminta ulang.
    var details: [String: MutualFundDetailResponse] = [:]
    /// Detail yang request-nya masih berjalan; produk yang sama tidak diminta dua kali.
    var loadingDetails: Set<String> = []
    /// Pembelian yang lolos `prepare` beserta hasilnya; hanya ini yang dikirim bersama PIN. Nil = harus diperiksa host
    /// lagi.
    var preparedPurchase: MutualFundPreparedPurchase?
    /// Penanda request rekening dan S&K terakhir; jawaban request lama tidak menimpa yang terbaru.
    var accountsRequestID: UUID?
    var termsRequestID: UUID?
    /// True setelah bridge membuang kartu ini (percakapan berganti): hasil host yang terlambat diabaikan.
    private(set) var isDetached = false
    let service: any MutualFundService
    /// Folder salinan dokumen; dari bridge = folder lampiran halaman, jadi ikut terhapus saat halaman ditutup. Nil =
    /// halaman sudah ditutup: unduhan yang terlambat tidak ditulis lagi.
    let onDocumentFolder: () -> URL?
    /// Dari bridge: sesi masih siap dan pesan kartu ini masih menunggu transaksi (aktif, belum punya `success-id`).
    private let onEligibleToTransact: (MutualFundFlow) -> Bool
    private let onChange: (MutualFundFlow, MutualFundState) -> Void
    private var isStarted = false

    init(
        service: any MutualFundService,
        onDocumentFolder: @escaping () -> URL? = { FileManager.default.temporaryDirectory },
        onEligibleToTransact: @escaping (MutualFundFlow) -> Bool = { _ in true },
        onChange: @escaping (MutualFundFlow, MutualFundState) -> Void = { _, _ in }
    ) {
        self.service = service
        self.onDocumentFolder = onDocumentFolder
        self.onEligibleToTransact = onEligibleToTransact
        self.onChange = onChange
    }

    /// Request transaksi (pemeriksaan, validasi) dan error-nya hanya untuk kartu yang belum dibuang dan masih
    /// menunggu transaksi; dicek sebelum memanggil host dan lagi saat jawabannya tiba.
    var isTransactable: Bool {
        !isDetached && onEligibleToTransact(self)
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

    /// Dipanggil bridge saat kartu dibuang, supaya request yang masih berjalan tidak membuka PIN atau error host di
    /// percakapan baru.
    func detach() {
        isDetached = true
    }

    func retryProducts() {
        guard state.catalog.products == .failed else { return }
        Task { await loadProducts() }
    }
}

// MARK: - Catalog

extension MutualFundFlow {
    func select(_ category: String) {
        state.catalog.select(category)
    }

    func selectCurrency(_ currency: String) {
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
