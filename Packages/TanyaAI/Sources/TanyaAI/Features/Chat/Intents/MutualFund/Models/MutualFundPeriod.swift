//
//  MutualFundPeriod.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

/// Periode grafik NAB. Urutan case = urutan chip. Host memetakan ke parameter request chart.
/// TODO: Daftar periode setelah 3 Bulan terpotong di foto app existing; konfirmasi daftar lengkap dengan UX/BE.
public enum MutualFundPeriod: CaseIterable, Sendable {
    case oneDay
    case oneWeek
    case oneMonth
    case threeMonths
    case oneYear

    /// Periode yang terpilih saat detail produk dibuka.
    static let initial = MutualFundPeriod.oneYear
}
