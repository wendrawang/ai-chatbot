//
//  ChatRowActions.swift
//  TanyaAI
//
//  Created by Wendra on 6/11/26.
//

import Foundation

/// Aksi dari dalam baris. Sel yang tampil memegang closure dari saat sel dibuat, jadi baris menerima penerus dari
/// `ChatTableController` yang selalu memanggil aksi terbaru, tanpa membangun ulang sel.
struct ChatRowActions {
    var onOpenLink: (String) -> Void = { _ in }
    var onSelectShortcut: (WelcomeShortcut) -> Void = { _ in }
    var onSelectFollowUp: (String) -> Void = { _ in }
    var onLeaveAgentQueue: () -> Void = {}
    /// File lokal yang dibuka di QuickLook halaman: "Lihat Detail" pada kartu lampiran (salinan file yang dikirim) dan
    /// dokumen produk reksa dana yang sudah diunduh host.
    var onPreviewFile: (URL) -> Void = { _ in }
    /// "Coba lagi" pada kartu lampiran yang gagal: `client_msg_id` kiriman itu.
    var onRetryAttachment: (String) -> Void = { _ in }
}
