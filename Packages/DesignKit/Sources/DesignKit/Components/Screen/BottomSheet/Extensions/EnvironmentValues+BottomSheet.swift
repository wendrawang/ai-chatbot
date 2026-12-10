//
//  EnvironmentValues+BottomSheet.swift
//  DesignKit
//
//  Created by Wendra on 14/11/26.
//

import SwiftUI

private struct BottomSheetFooterPlacementKey: EnvironmentKey {
    static let defaultValue = BottomSheetFooterPlacement.inline
}

private struct BottomSheetScrolledToEndKey: EnvironmentKey {
    // Nama `defaultValue` wajib dari protocol `EnvironmentKey` SwiftUI, jadi tidak bisa berawalan `is`.
    // swiftlint:disable:next boolean_prefix
    static let defaultValue = true
}

public extension EnvironmentValues {
    /// `.pinned` untuk isi yang sedang berada di dalam `BottomSheet`; dibaca `bottomSheetFooter` untuk tahu footer-nya
    /// ditempel wadah atau tampil biasa di bawah isi.
    internal var bottomSheetFooterPlacement: BottomSheetFooterPlacement {
        get { self[BottomSheetFooterPlacementKey.self] }
        set { self[BottomSheetFooterPlacementKey.self] = newValue }
    }

    /// Ujung isi `BottomSheet` sudah terlihat: isi tidak perlu di-scroll, atau sudah digulir sampai bawah. Dibaca isi
    /// sheet, mis. tombol "Setuju" yang baru aktif setelah dokumen dibaca sampai habis. Di luar sheet selalu true.
    var isBottomSheetScrolledToEnd: Bool {
        get { self[BottomSheetScrolledToEndKey.self] }
        set { self[BottomSheetScrolledToEndKey.self] = newValue }
    }
}
