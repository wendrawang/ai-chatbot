//
//  HTMLContentStyle.swift
//  DesignKit
//
//  Created by Wendra on 3/12/26.
//

/// Cara `HTMLContent` menampilkan HTML dari BE.
public enum HTMLContentStyle: Sendable {
    /// Font, ukuran, warna, dan jarak baris mengikuti HTML dari BE apa adanya; hanya viewport selebar layar, tanpa
    /// margin, latar transparan, dan gambar tidak melebihi lebar.
    case original
    /// Fira Sans dari bundle DesignKit, ukuran teks body, dan warna teks/tautan dari token.
    case design
}
