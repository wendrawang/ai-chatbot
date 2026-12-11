//
//  CustomMotion.swift
//  DesignKit
//
//  Created by Wendra on 12/11/26.
//

import Foundation

/// Durasi animasi custom dalam detik. Waktu tidak pernah di-scale, dan pemakainya menghormati Reduce Motion.
public enum CustomMotion {
    /// Bottom sheet naik dari bawah dan latar gelapnya muncul.
    /// TODO: Konfirmasi durasi dengan desain; sementara mengikuti rasa sheet bawaan iOS.
    public static let sheetSlide: TimeInterval = 0.25
    /// Snackbar `ActionBanner` muncul dan hilang dengan fade opacity; fade tetap dipakai saat Reduce Motion karena
    /// tidak ada gerakan. TODO: Konfirmasi durasi dengan desain; belum ada di Figma.
    public static let bannerFade: TimeInterval = 0.3
    /// Lama `Snackbar` tampil sebelum hilang sendiri. TODO: Konfirmasi durasi dengan desain; belum ada di Figma.
    public static let snackbarVisible: TimeInterval = 3
    /// Satu titik `TypingDots` turun atau naik; satu pantulan penuh (turun lalu naik) = dua kali nilai ini.
    /// TODO: Konfirmasi durasi dengan desain; sementara mengikuti referensi loader.
    public static let typingDotBounce: TimeInterval = 0.5
    /// Jeda mulai tiap titik dari kiri; jumlahnya = jumlah titik.
    public static let typingDotDelays: [TimeInterval] = [0, 0.2, 0.4]
}
