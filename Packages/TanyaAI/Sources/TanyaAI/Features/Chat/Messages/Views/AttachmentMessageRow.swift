//
//  AttachmentMessageRow.swift
//  TanyaAI
//
//  Created by Wendra on 27/11/26.
//

import DesignKit
import SwiftUI

/// Lampiran yang dikirim nasabah: kartu file rata kanan. Selama dikirim tidak ada tombol; setelah ack "Lihat Detail"
/// membuka salinan lokalnya; saat gagal "Coba lagi" mengirim ulang dengan `client_msg_id` yang sama, selama sesi agen
/// asalnya masih melayani (setelah itu kartu gagal tanpa tombol).
@MainActor
struct AttachmentMessageRow: View {
    @Environment(\.locale) private var locale
    let question: LocalQuestion
    let file: ChatAttachmentFile
    let onOpen: (URL) -> Void
    let onRetry: (String) -> Void

    var body: some View {
        FileCard(name: file.name, kind: file.isImage ? .image : .document, status: status, onAction: act)
            .frame(maxWidth: .infinity, alignment: .trailing)
            .accessibilityIdentifier(identifier)
    }
}

// MARK: - Helpers

private extension AttachmentMessageRow {
    var status: FileCardStatus {
        if question.isFailed {
            return .failed(
                note: String(ChatCopy.attachmentFailed, locale: locale),
                action: question.isRetryable ? String(ChatCopy.attachmentRetry, locale: locale) : nil
            )
        }
        guard question.isSent else { return .sending(note: String(ChatCopy.attachmentSending, locale: locale)) }
        return .ready(action: String(ChatCopy.attachmentDetail, locale: locale))
    }

    var identifier: String {
        if question.isFailed { return ChatElementIdentifier.failedAttachment }
        return question.isSent ? ChatElementIdentifier.attachment : ChatElementIdentifier.sendingAttachment
    }

    /// Tombol hanya ada saat siap atau gagal yang masih bisa dikirim ulang; penjagaan tetap ada bila status berganti
    /// tepat saat diketuk.
    func act() {
        if question.isFailed {
            guard question.isRetryable else { return }
            return onRetry(question.id)
        }
        onOpen(file.url)
    }
}
