//
//  SandboxMutualFundData.swift
//  TanyaAISandboxApp
//
//  Created by Wendra on 2/12/26.
//

import Foundation
import TanyaAI

/// Data dummy `--mutual-fund-demo` dengan nama produk, rekening, dan manajer investasi fiktif (repo publik): pasar uang
/// 7 produk, pendapatan tetap 4, campuran 3, saham 21 (saham di atas profil risiko nasabah). Satu daftar penuh seperti
/// respons BE; nama jenis ikut di tiap produk.
enum SandboxMutualFundData {
    private static let groups = [
        SandboxMutualFundGroup(
            category: "Pasar Uang", prefix: "Dana Kas", count: 7, basePrice: 1_300,
            metricLabel: "YTM", riskLabel: "Rendah", isAboveRiskProfile: false
        ),
        SandboxMutualFundGroup(
            category: "Pendapatan Tetap", prefix: "Obligasi", count: 4, basePrice: 1_800,
            metricLabel: "YTM", riskLabel: "Rendah - Menengah", isAboveRiskProfile: false
        ),
        SandboxMutualFundGroup(
            category: "Campuran", prefix: "Campuran", count: 3, basePrice: 2_400,
            metricLabel: "Return 1Y", riskLabel: "Menengah", isAboveRiskProfile: false
        ),
        SandboxMutualFundGroup(
            category: "Saham", prefix: "Saham", count: 21, basePrice: 3_100,
            metricLabel: "Return 1Y", riskLabel: "Tinggi", isAboveRiskProfile: true
        )
    ]

    static let accounts = [
        MutualFundAccount(id: "account-1", title: "Tabungan Nusa - 2345 5678 2386", subtitle: "IDR 120.000.000"),
        MutualFundAccount(id: "account-2", title: "Giro Nusa - 7781 2003 4551", subtitle: "IDR 45.500.000")
    ]

    /// Contoh teks konfirmasi dari ringkasan pembelian; di host, teks ini dari respons service ringkasan.
    static let confirmation =
        "Nilai investasi dapat naik atau turun. Pastikan produk ini sesuai dengan tujuan investasimu."

    /// Contoh penanda S&K dari respons BE yang ikut dikirim ke ACK.
    static let termsID = "TNC-FIKTIF-01"

    static let terms = """
        <h3>Syarat &amp; Ketentuan Pembelian Reksa Dana</h3>
        <p>Dokumen contoh untuk sandbox. Isi asli berasal dari API syarat &amp; ketentuan.</p>
        <ol>
        <li>Nilai investasi reksa dana dapat naik atau turun.</li>
        <li>Kinerja masa lalu tidak mencerminkan kinerja masa depan.</li>
        <li>Pembelian diproses sesuai jam bursa yang berlaku.</li>
        <li>Transaksi setelah batas waktu diproses pada hari bursa berikutnya.</li>
        <li>Nilai aktiva bersih yang dipakai adalah nilai pada hari transaksi diproses.</li>
        <li>Unit penyertaan dicatat setelah dana diterima bank kustodian.</li>
        <li>Konfirmasi kepemilikan unit dikirim oleh bank kustodian.</li>
        <li>Biaya pembelian sudah termasuk dalam nominal yang dibayarkan.</li>
        <li>Penjualan kembali mengikuti ketentuan prospektus produk.</li>
        <li>Pembelian tidak dapat dibatalkan setelah PIN transaksi diterima.</li>
        <li>Informasi produk dapat berubah sesuai keputusan manajer investasi.</li>
        <li>Nasabah wajib membaca prospektus sebelum memutuskan berinvestasi.</li>
        <li>Pajak atas hasil investasi mengikuti peraturan perpajakan yang berlaku.</li>
        <li>Bank bertindak sebagai agen penjual efek reksa dana, bukan manajer investasi.</li>
        <li>Perubahan data nasabah harus diperbarui sebelum transaksi berikutnya.</li>
        <li>Pengaduan dapat disampaikan melalui layanan nasabah yang tersedia.</li>
        <li>Ketentuan ini tunduk pada hukum yang berlaku di Indonesia.</li>
        </ol>
        <p>Reksa dana bukan produk perbankan dan tidak dijamin oleh lembaga penjamin simpanan.</p>
        <p>Baca juga <a href="https://example.com/ringkasan">ringkasan produk</a>.</p>
        """

    static var products: [MutualFundProduct] {
        groups.flatMap { group in
            (1...group.count).map { index in
                MutualFundProduct(
                    id: "\(group.prefix)-\(index)",
                    name: "\(group.prefix) Nusa \(index)",
                    logoURL: nil,
                    category: group.category,
                    currency: index % 5 == 0 ? "USD" : "IDR",
                    netAssetValue: group.basePrice + Double(index * 37) + Double(index) / 100,
                    highlight: MutualFundMetric(
                        label: group.metricLabel,
                        percent: Double(index * 37 % 90 - 15) / 10
                    ),
                    isAboveRiskProfile: group.isAboveRiskProfile
                )
            }
        }
    }

    static func detail(productID: String) -> MutualFundDetail {
        let category = products.first { $0.id == productID }?.category
        let group = groups.first { $0.category == category }
        return MutualFundDetail(
            productID: productID,
            riskLevel: group?.riskLabel ?? "Rendah",
            managedAssets: "IDR 8,8 T",
            minimumPurchase: 10_000,
            minimumRedemption: 100_000,
            allocations: [
                MutualFundAllocation(label: "Pasar Uang", percent: 5.11),
                MutualFundAllocation(label: "Pendapatan Tetap", percent: 0),
                MutualFundAllocation(label: "Saham", percent: 94.89)
            ],
            documents: [
                MutualFundDocument(id: "prospectus", title: "Prospektus", url: SandboxOptions.mutualFundDocumentURL),
                MutualFundDocument(
                    id: "fact-sheet", title: "Fund Fact Sheet", url: SandboxOptions.mutualFundDocumentURL),
                MutualFundDocument(
                    id: "insurance", title: "Asuransi Reksa Dana Berjangka", url: SandboxOptions.mutualFundDocumentURL)
            ]
        )
    }
}
