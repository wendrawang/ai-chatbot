//
//  TypingDotsStyle.swift
//  DesignKit
//
//  Created by Wendra on 11/12/26.
//

import Foundation

/// Gaya `TypingDots`; animasi pantulnya sama, hanya ukuran dan warna titik yang berbeda.
public enum TypingDotsStyle: Equatable {
    /// Titik abu besar bergradasi dan bergaris, berdiri sendiri tanpa teks (mis. jawaban sedang disiapkan).
    case loader
    /// Titik kecil berwarna polos di sebelah kiri teks status (mis. agen sedang mengetik).
    case inline
}
