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

    /// Rekening bawaan saat langkah pembelian dibuka; nil = nasabah memilih sendiri. `currencyCode` = mata uang produk
    /// terpilih dari daftar produk (mis. "IDR"), supaya host hanya mengembalikan rekening dengan mata uang itu.
    func defaultAccount(currencyCode: String) async throws -> MutualFundAccount?

    /// Daftar rekening sumber dana untuk mata uang produk terpilih (`currencyCode`), diambil saat pilihan sumber dana
    /// dibuka.
    func accounts(currencyCode: String) async throws -> [MutualFundAccount]

    /// Syarat & ketentuan produk berbentuk HTML, diambil saat sheet syarat & ketentuan dibuka.
    func terms(productID: String) async throws -> String

    /// Pemeriksaan pembelian sebelum PIN (mis. nominal minimum, saldo). `detail` = `context` dari `detail(productID:)`
    /// produk yang dibeli. Kembalikan semua data yang dibutuhkan service PIN dan ACK, termasuk bagian `detail` yang
    /// masih diperlukan. Throw = sheet PIN tidak dibuka dan `presentError(_:)` dipanggil.
    func prepare(
        _ request: MutualFundPurchaseRequest,
        detail: any MutualFundDetailContext
    ) async throws -> any MutualFundPreparation

    /// Host memverifikasi PIN memakai mekanisme existing, lalu mengirim ACK hanya setelah sukses. `preparation` = hasil
    /// `prepare` terakhir untuk `request` yang sama. PIN diteruskan sekali dan tidak boleh disimpan atau dicatat.
    /// Petakan kegagalan ke `MutualFundSubmissionError`.
    func submit(
        _ request: MutualFundPurchaseRequest,
        preparation: any MutualFundPreparation,
        pin: String
    ) async throws -> MutualFundReceipt

    /// Host menampilkan error miliknya (bottom sheet/snackbar existing), mis. pemeriksaan sebelum PIN atau ACK gagal.
    func presentError(_ error: Error)

    /// Host mengunduh lalu menampilkan dokumen (mis. prospektus PDF) dengan flow existing.
    func openDocument(_ document: MutualFundDocument)

    /// Tautan yang diketuk di syarat & ketentuan; arahkan seperti link chat (webview atau deeplink host).
    func openLink(_ url: URL)

    /// "Lihat Bukti Transaksi": deeplink bukti transaksi milik host untuk transaksi dengan `successID` ini.
    func openTransactionReceipt(successID: String)
}
