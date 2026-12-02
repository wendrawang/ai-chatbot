//
//  CustomTextLines.swift
//  DesignKit
//
//  Created by Wendra on 18/10/26.
//

/// Batas jumlah baris per peran teks. Jumlah baris tidak pernah di-scale.
/// Ubah di sini agar semua layar dengan peran yang sama ikut berubah.
public enum CustomTextLines {
    /// Editor composer tumbuh dari satu sampai empat baris, lalu scroll di dalam field.
    public static let composerInput = 1...4
    public static let headerTitle = 1
    public static let textChip = 1
    /// Placeholder field teks satu baris.
    public static let fieldInput = 1
    /// Teks `ChoiceChip` dan `ToneBadge`.
    public static let chip = 1
    /// Label sumbu `LineChart`.
    public static let axisLabel = 1
}
