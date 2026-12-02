//
//  MutualFundService.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

/// Kontrak pembelian reksa dana yang diimplementasikan host memakai service existing. Semua request dipanggil FE
/// (bukan lewat bot); host mengembalikan model TanyaAI yang sudah dipetakan dari respons BE.
@MainActor
public protocol MutualFundService: AnyObject {
    /// Dipanggil pertama saat intent diterima: apakah form boleh ditampilkan. Throw = kartu tidak tampil di chat dan
    /// host menampilkan alasannya sendiri (sheet/error existing), sama seperti inquiry Surat Referensi.
    func validate() async throws

    /// Profil risiko nasabah. Dipanggil paralel dengan `products()`; gagal tidak menahan daftar produk.
    func riskProfile() async throws -> MutualFundRiskProfile

    /// Semua produk sekaligus. Urut, filter, dan pembagian per tipe berjalan di app tanpa request baru.
    func products() async throws -> [MutualFundProduct]

    /// Detail produk yang dipilih; dipanggil paralel dengan `chart(productID:period:)`.
    func detail(productID: String) async throws -> MutualFundDetail

    /// Titik grafik NAB dan perubahannya untuk satu periode.
    func chart(productID: String, period: MutualFundPeriod) async throws -> MutualFundChart

    /// Host mengunduh lalu menampilkan dokumen (mis. prospektus PDF) dengan flow existing.
    func openDocument(_ document: MutualFundDocument)

    /// "Lihat detail lengkap": halaman detail produk milik host.
    func openProductDetail(productID: String)
}
