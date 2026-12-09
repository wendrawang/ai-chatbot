//
//  BottomSheetFocus.swift
//  DesignKit
//
//  Created by Wendra on 13/11/26.
//

/// Penanda bagian isi sheet yang harus terlihat begitu isi mulai di-scroll, mis. pilihan yang sudah terpilih di
/// daftar panjang. Dipasang sebagai `.id(BottomSheetFocus.target)` pada satu view di dalam isi; `BottomSheet` lalu
/// menggulirnya ke tengah. Tanpa penanda, isi mulai dari atas. Case enum sudah `Hashable`, jadi langsung jadi id.
enum BottomSheetFocus {
    case target
}
