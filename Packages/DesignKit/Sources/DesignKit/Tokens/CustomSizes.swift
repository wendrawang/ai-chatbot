//
//  CustomSizes.swift
//  DesignKit
//
//  Created by Wendra on 15/10/26.
//

import CoreGraphics

/// Dimensi desain (point pada artwork 375) yang belum ada di `FigmaSize`.
/// Setiap nilai di sini SELALU dipakai dengan `.scaledToArtwork`.
/// Cek `FigmaSize` dulu; minta tim desain menambah token agar nilai custom bisa dihapus.
/// Kelompok bersama dinamai per peran (`Header`, `Card`, `Shadow`); nilai milik satu komponen
/// memakai nama komponennya (`Composer`) supaya ikut terhapus bersama komponen itu.
public enum CustomSizes {
    /// Mengikuti navigation bar host (padding bawah 15, kiri-kanan 20). Padding atas dari tepi layar
    /// ada di `CustomScreenInsets` karena tidak di-scale.
    public enum Header {
        public static let bottomPadding: CGFloat = 15
        public static let horizontalPadding: CGFloat = 20
    }

    public enum Card {
        public static let cornerRadius: CGFloat = 8
    }

    public enum Chip {
        public static let cornerRadius: CGFloat = 16
        public static let suggestionCornerRadius: CGFloat = 20
    }

    /// Gambar bulat di atas sapaan halaman sambutan; 60 disesuaikan user di Byon (28 Oktober 2026).
    /// TODO: Konfirmasi dengan nilai Figma final.
    public enum Emblem {
        public static let size: CGFloat = 60
    }

    public enum Shadow {
        public static let radius: CGFloat = 10
        public static let offsetY: CGFloat = 2
    }

    /// Bubble pesan nasabah: radius tiga sudut (kanan bawah siku) dan jarak minimum dari tepi kiri.
    /// TODO: Cocokkan dengan nilai Figma; sementara estimasi dari screenshot (sama dengan PR #36).
    public enum MessageBubble {
        public static let cornerRadius: CGFloat = 16
        public static let outgoingLeadingInset: CGFloat = 48
    }

    /// Jarak pantul sebanding dengan referensi loader (10 / 16 dari ukuran titik).
    /// TODO: Cocokkan dengan Figma; ukuran loader diperkecil dari referensi agar pas di daftar chat.
    public enum TypingDots {
        public static let dot: CGFloat = 8
        /// Jarak turun titik saat memantul.
        public static let bounce: CGFloat = 5
        /// Gaya `.inline` di sebelah kiri teks status.
        public static let inlineDot: CGFloat = 4
        public static let inlineBounce: CGFloat = 2.5
    }

    public enum Composer {
        public static let sendButton: CGFloat = 24
    }

    /// Perkiraan awal tinggi baris table sebelum terukur; bukan nilai Figma dan tidak terlihat di layar.
    public enum HostedTable {
        public static let estimatedRowHeight: CGFloat = 80
        /// Table menganggap tinggi 0 sebagai belum terukur dan memakai tinggi bawaan. Pecahan bisa membulat ke 0 lewat
        /// `scaledToArtwork`, jadi nilainya 1; baris kosong tetap tidak terlihat karena sel transparan.
        public static let minimumRowHeight: CGFloat = 1
    }

    /// Garis quote, radius code block, dan lebar kolom penanda list (hanging indent) pada `MarkdownContent`.
    /// TODO: Cocokkan dengan nilai Figma; sementara estimasi dari screenshot.
    public enum Markdown {
        public static let quoteBarWidth: CGFloat = 3
        public static let cornerRadius: CGFloat = 8
        public static let listMarkerWidth: CGFloat = 8
        public static let imageHeight: CGFloat = 200
        public static let imageMaxSide: CGFloat = 335
    }

    /// Wadah bottom sheet: radius sudut atas, ukuran grabber, jarak geser ke bawah yang menutup sheet saat dilepas,
    /// dan jarak tambahan dari status bar pada layar tanpa notch.
    /// TODO: Cocokkan dengan nilai Figma; sementara estimasi dari foto.
    public enum BottomSheet {
        public static let cornerRadius: CGFloat = 20
        public static let handleWidth: CGFloat = 40
        public static let handleHeight: CGFloat = 4
        public static let dismissDistance: CGFloat = 80
        public static let classicTopGap: CGFloat = 16
    }

    /// Indikator pilihan (radio dan centang) dan area loading pada daftar pilihan di bottom sheet.
    /// TODO: Cocokkan dengan nilai Figma; sementara estimasi dari foto.
    public enum OptionList {
        public static let indicator: CGFloat = 20
        public static let radioDotInset: CGFloat = 5
        public static let checkboxCornerRadius: CGFloat = 4
        public static let loadingHeight: CGFloat = 120
    }

    /// Sheet PIN `PinEntry`, dari Figma `_Input OTP PIN DEBIT TRANSACTION` dan `Device/Keyboard PIN Custom`: lebar
    /// judul 335 (`padding` 20, juga jarak antarbaris keypad), gembok 48, titik 24 dengan padding 2, tombol
    /// lingkaran 60 bergaris 1.
    /// TODO: `dotSpacing` diukur dari foto layar Figma; konfirmasi angkanya.
    public enum PinEntry {
        public static let padding: CGFloat = 20
        public static let lockSize: CGFloat = 48
        public static let dotSize: CGFloat = 24
        public static let dotInset: CGFloat = 2
        public static let dotSpacing: CGFloat = 12
        public static let keySize: CGFloat = 60
        public static let keyStroke: CGFloat = 1
    }

    /// Jarak atas-bawah label tombol isi penuh, mis. Konfirmasi di form dan Pilih di daftar pilihan banyak.
    /// TODO: Cocokkan dengan nilai Figma; sementara estimasi dari foto.
    public enum FilledButton {
        public static let verticalPadding: CGFloat = 12
    }

    /// Lingkaran langkah aktif, titik langkah lain, dan tebal garis penyambung `StepIndicator`.
    /// TODO: Cocokkan dengan nilai Figma; sementara estimasi dari foto Figma.
    public enum StepIndicator {
        public static let active: CGFloat = 28
        public static let dot: CGFloat = 12
        public static let line: CGFloat = 2
        public static let checkInset: CGFloat = 6
    }

    /// Logo bulat di kepala detail produk.
    /// TODO: Cocokkan dengan nilai Figma; sementara estimasi dari foto app existing.
    public enum Logo {
        public static let size: CGFloat = 40
    }

    /// Tinggi bar `ProportionBar` dan kotak warna legendanya.
    /// TODO: Cocokkan dengan nilai Figma; sementara estimasi dari foto sketch.
    public enum ProportionBar {
        public static let height: CGFloat = 16
        public static let swatch: CGFloat = 12
    }

    /// Area ilustrasi `EmptyState`.
    /// TODO: Cocokkan dengan nilai Figma; sementara estimasi dari foto sketch.
    public enum EmptyState {
        public static let illustration: CGFloat = 96
    }

    /// Kotak ikon dan chevron bulat pada kartu aksi.
    /// TODO: Cocokkan dengan nilai Figma; sementara estimasi dari screenshot.
    public enum ActionCard {
        public static let iconBox: CGFloat = 40
        public static let chevron: CGFloat = 20
    }

    /// Kartu file: kartu luar, baris file di dalamnya, kotak ikon, dan baris bawah setinggi tombol aksi.
    /// TODO: Cocokkan dengan nilai Figma; sementara estimasi dari foto Figma kartu "Lihat Detail".
    public enum FileCard {
        public static let width: CGFloat = 270
        public static let cornerRadius: CGFloat = 16
        public static let rowCornerRadius: CGFloat = 12
        public static let iconBox: CGFloat = 40
        public static let iconCornerRadius: CGFloat = 8
        public static let footerHeight: CGFloat = 32
    }
}
