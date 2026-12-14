//
//  AttachmentPickerGate.swift
//  TanyaAI
//
//  Created by Wendra on 30/11/26.
//

import Foundation

/// Penjaga hasil picker lampiran. Callback picker membawa izin dari saat picker dibuka; hasilnya hanya diteruskan
/// bila izin itu masih yang berlaku. Akses lampiran dicabut (agen tidak melayani lagi, sesi berganti, koneksi
/// ditutup, atau host menonaktifkan halaman) = izin dibuang dan identitas akses diganti, sehingga file yang masih
/// disalin dari picker lama tidak lolos lewat picker baru di sesi agen yang sama.
struct AttachmentPickerGate: Equatable {
    /// Izin picker yang masih berlaku; nil = tidak ada.
    private(set) var grant: AttachmentPickerGrant?
    private var accessID = UUID()

    /// Picker dibuka untuk `session`; callback picker itu memakai `grant` yang baru.
    mutating func open(for session: AgentSessionKey) {
        grant = AttachmentPickerGrant(session: session, accessID: accessID)
    }

    /// Akses lampiran sekarang (nil = tidak tersedia). True = izin yang berlaku dicabut dan picker yang terbuka harus
    /// ditutup; izin untuk sesi yang masih sama tetap berlaku.
    mutating func revoke(unlessFor session: AgentSessionKey?) -> Bool {
        guard let grant, grant.session != session else { return false }
        self.grant = nil
        accessID = UUID()
        return true
    }

    /// Hasil picker dengan izin ini boleh diteruskan.
    func accepts(_ candidate: AttachmentPickerGrant?) -> Bool {
        guard let candidate else { return false }
        return candidate == grant
    }
}
