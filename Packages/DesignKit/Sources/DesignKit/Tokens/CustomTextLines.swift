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
    /// Field satu baris: placeholder field teks, dan nilai `SelectField` yang dibatasi satu baris (mis. jenis reksa
    /// dana).
    public static let fieldInput = 1
    /// Nama file dan baris status `FileCard`; nama panjang dipotong di tengah.
    public static let fileCard = 1
    /// Teks `ToneBadge`.
    public static let chip = 1
    /// Judul `ValueRow`, mis. nama produk reksa dana; lebih panjang dipotong "…".
    public static let valueRowTitle = 2
}
