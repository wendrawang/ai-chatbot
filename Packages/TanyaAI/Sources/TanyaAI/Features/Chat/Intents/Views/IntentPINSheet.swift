//
//  IntentPINSheet.swift
//  TanyaAI
//
//  Created by Wendra on 4/12/26.
//

import DesignKit
import SwiftUI

/// Isi bottom sheet PIN transaksi milik kartu intent: PIN diteruskan sekali lewat `onSubmit` dan tidak disimpan. PIN
/// salah = pesan di bawah titik dan input kosong; ACK gagal = sheet ditutup dulu, lalu `onAcknowledgementError`
/// meneruskan error ke host.
@MainActor
struct IntentPINSheet: View {
    @Environment(\.locale) private var locale
    @Binding var activeSheet: ChatSheet?
    @State private var pin = String()
    @State private var acknowledgementError: Error?
    let item: ChatSheet
    /// Pesan PIN salah dari host; kosong = copy umum, nil = tidak ada pesan.
    let pinError: String?
    let isSubmitting: Bool
    let onSubmit: (String) async throws -> Bool
    /// Nasabah mulai mengetik lagi; pemakai menghapus pesan PIN salah.
    let onTyping: () -> Void
    let onAcknowledgementError: (Error) -> Void

    var body: some View {
        PinEntry(
            title: String(ChatCopy.intentPIN, locale: locale),
            pin: $pin,
            length: TransactionPIN.length,
            error: errorText,
            isLoading: isSubmitting,
            deleteLabel: String(ChatCopy.intentDeleteDigit, locale: locale),
            onComplete: complete
        )
        .onChange(of: pin.isEmpty) { isEmpty in
            if !isEmpty { onTyping() }
        }
        .onDisappear(perform: didClose)
    }
}

// MARK: - Helpers

private extension IntentPINSheet {
    var errorText: String? {
        guard let pinError else { return nil }
        return pinError.isEmpty ? String(ChatCopy.intentPinFailed, locale: locale) : pinError
    }

    func complete(_ value: String) {
        pin = String()
        Task {
            do {
                let isSubmitted = try await onSubmit(value)
                if isSubmitted, activeSheet == item { activeSheet = nil }
            } catch {
                guard activeSheet == item else { return }
                acknowledgementError = error
                activeSheet = nil
            }
        }
    }

    func didClose() {
        pin = String()
        guard let error = acknowledgementError else { return }
        acknowledgementError = nil
        onAcknowledgementError(error)
    }
}
