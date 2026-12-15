//
//  MutualFundService.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Kontrak pembelian reksa dana yang diimplementasikan host memakai service existing. Semua request dipanggil FE
/// (bukan lewat bot); host mengembalikan model TanyaAI yang sudah dipetakan dari respons BE.
@MainActor
public protocol MutualFundService: AnyObject {
    /// Dipanggil pertama saat intent diterima: apakah form boleh ditampilkan. Throw = kartu tidak tampil di chat dan
    /// host menampilkan alasannya sendiri (sheet/error existing), sama seperti inquiry Surat Referensi.
    func validate() async throws

    /// Semua produk sekaligus, urutan BE dipakai apa adanya, termasuk penanda risiko di atas profil nasabah.
    func products() async throws -> [MutualFundProduct]

    /// Informasi produk untuk langkah kedua beserta data host (`context`) yang dibutuhkan `prepare`.
    func detail(productID: String) async throws -> MutualFundDetailResponse

    /// Daftar rekening sumber dana untuk mata uang produk terpilih (`currencyCode`), diambil saat pilihan sumber dana
    /// dibuka. Tiap rekening membawa data host (`context`) yang diteruskan ke `prepare` bila rekening itu dipilih.
    func accounts(currencyCode: String) async throws -> [MutualFundAccountResponse]

    /// Syarat & ketentuan pembelian reksa dana berbentuk HTML, diambil saat sheet syarat & ketentuan dibuka, beserta
    /// data host (`context`) yang diteruskan ke `prepare` setelah nasabah menyetujuinya. Kode S&K milik host, jadi
    /// tidak bergantung pada produk.
    func terms() async throws -> MutualFundTermsResponse

    /// "Konfirmasi" langkah pembelian: pemeriksaan nominal lalu ringkasan pembelian. `detail` = `context` dari
    /// `detail(productID:)` produk yang dibeli; `account` = `context` rekening terpilih dari `accounts(currencyCode:)`;
    /// `terms` = `context` S&K yang disetujui dari `terms()`. Kembalikan teks konfirmasi dari ringkasan (nil bila
    /// tidak ada) beserta semua data yang dibutuhkan langkah berikutnya, termasuk bagian `detail`, `account`, dan
    /// `terms` yang masih diperlukan `validatePurchase` dan `submit` (mis. objek S&K untuk ACK).
    /// Throw = `presentError(_:)`.
    func prepare(
        _ request: MutualFundPurchaseRequest,
        detail: any MutualFundDetailContext,
        account: any MutualFundAccountContext,
        terms: any MutualFundTermsContext
    ) async throws -> MutualFundPreparationResponse

    /// Validasi pembelian setelah nasabah menyetujui konfirmasi (langsung setelah `prepare` bila tanpa konfirmasi).
    /// `preparation` = hasil `prepare` untuk `request` yang sama. Kembalikan data yang dibutuhkan service PIN dan ACK;
    /// boleh `preparation` yang sama bila validasi tidak menambah data. Throw = sheet PIN tidak dibuka dan
    /// `presentError(_:)` dipanggil.
    func validatePurchase(
        _ request: MutualFundPurchaseRequest,
        preparation: any MutualFundPreparation
    ) async throws -> any MutualFundPreparation

    /// Host memverifikasi PIN memakai mekanisme existing, lalu mengirim ACK hanya setelah sukses. `preparation` = hasil
    /// `validatePurchase` terakhir untuk `request` yang sama. PIN diteruskan sekali dan tidak boleh disimpan atau
    /// dicatat. Petakan kegagalan ke `MutualFundSubmissionError`.
    func submit(
        _ request: MutualFundPurchaseRequest,
        preparation: any MutualFundPreparation,
        pin: String
    ) async throws -> MutualFundReceipt

    /// Host menampilkan error miliknya (bottom sheet/snackbar existing), mis. pemeriksaan, validasi, atau ACK gagal.
    func presentError(_ error: Error)

    /// Host mengunduh isi dokumen (mis. prospektus PDF) dari `document.url` lewat network layer existing (header,
    /// pinning, timeout milik host), lalu mengembalikan datanya. Package menyimpan salinan di folder sementaranya dan
    /// menampilkannya di QuickLook; salinan dihapus saat halaman chat ditutup. Throw = `presentError(_:)`.
    func download(_ document: MutualFundDocument) async throws -> Data

    /// Tautan yang diketuk di syarat & ketentuan; arahkan seperti link chat (webview atau deeplink host).
    func openLink(_ url: URL)

    /// "Lihat Bukti Transaksi": deeplink bukti transaksi milik host untuk transaksi dengan `successID` ini.
    func openTransactionReceipt(successID: String)
}
