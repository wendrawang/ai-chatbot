//
//  BadgeTone.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

/// Warna `ToneBadge`. Arti (naik, turun, informasi) dipilih pemakai dari datanya.
public enum BadgeTone: Equatable {
    /// Teks hijau di latar hijau muda, mis. return naik.
    case positive
    /// Teks merah di latar merah muda, mis. nilai turun.
    case negative
    /// Teks gelap di latar abu-abu muda, mis. label informasi.
    case neutral
}
