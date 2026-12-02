//
//  MutualFundListing.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

/// Hasil filter dan urut satu kali untuk satu tampilan daftar: jumlah produk, kondisi kosong, produk yang tampil, dan
/// "Lihat semua" memakai hasil yang sama, bukan mengurutkan ulang daftar untuk tiap kebutuhan.
struct MutualFundListing: Equatable {
    /// Produk jenis ini yang lolos filter, sudah diurutkan.
    let matching: [MutualFundProduct]
    let visible: [MutualFundProduct]
    let isExpandable: Bool
    /// Daftar sudah dibuka penuh dan lebih panjang dari pratinjau, jadi "Tampilkan lebih sedikit" tampil.
    let isCollapsible: Bool

    init(matching: [MutualFundProduct], isExpanded: Bool) {
        self.matching = matching
        let isLimited = !isExpanded && matching.count > MutualFundRules.previewCount
        visible = isLimited ? Array(matching.prefix(MutualFundRules.previewCount)) : matching
        isExpandable = isLimited
        isCollapsible = isExpanded && matching.count > MutualFundRules.previewCount
    }
}
