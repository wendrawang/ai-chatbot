//
//  FileCardStatus.swift
//  DesignKit
//
//  Created by Wendra on 27/11/26.
//

/// Keadaan file pada `FileCard`. Copy dari pemakai; DesignKit hanya menentukan tampilannya. Setiap status hanya
/// mengganti isi baris bawah dan warna kotak ikon, jadi tinggi kartu tetap sama saat status berganti.
public enum FileCardStatus: Equatable {
    /// Sedang diproses (mis. dikirim): ikon abu-abu, spinner dan keterangan di baris bawah, tanpa tombol.
    case sending(note: String)
    /// Siap: hanya tombol aksi (mis. lihat detail) di baris bawah.
    case ready(action: String)
    /// Gagal: keterangan merah lalu tombol aksi (mis. coba lagi), dengan garis tepi merah. Aksi nil = tidak ada yang
    /// bisa dilakukan lagi (mis. kesempatan kirim ulang sudah lewat), jadi hanya keterangan yang tampil.
    case failed(note: String, action: String?)

    /// Nil saat siap: baris bawah hanya berisi tombol.
    var note: String? {
        switch self {
        case .sending(let note), .failed(let note, _):
            return note
        case .ready:
            return nil
        }
    }

    /// Nil selama diproses atau saat gagal tanpa aksi: tidak ada tombol.
    var action: String? {
        switch self {
        case .sending:
            return nil
        case .ready(let action):
            return action
        case .failed(_, let action):
            return action
        }
    }

    var isSending: Bool {
        guard case .sending = self else { return false }
        return true
    }

    var isFailed: Bool {
        guard case .failed = self else { return false }
        return true
    }
}
