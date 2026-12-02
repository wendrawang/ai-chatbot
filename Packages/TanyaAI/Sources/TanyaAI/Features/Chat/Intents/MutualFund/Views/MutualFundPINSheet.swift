//
//  MutualFundPINSheet.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import DesignKit
import SwiftUI

/// Isi bottom sheet PIN pembelian reksa dana, sama seperti PIN Surat Referensi: PIN diteruskan sekali ke host lewat
/// `onSubmit` dan tidak disimpan. PIN salah = pesan di bawah titik dan input kosong; ACK gagal = sheet ditutup dulu,
/// lalu host menampilkan error miliknya.
@MainActor
struct MutualFundPINSheet: View {
    @Environment(\.locale) private var locale
    @ObservedObject var flow: MutualFundFlow
    @Binding var activeSheet: ChatSheet?
    @State private var pin = String()
    @State private var acknowledgementError: Error?
    let item: ChatSheet
    let isSubmitting: Bool
    let onSubmit: (String) async throws -> Bool

    var body: some View {
        PinEntry(
            title: String(ChatCopy.mutualFundPIN, locale: locale),
            pin: $pin,
            length: TransactionPIN.length,
            error: errorText,
            deleteLabel: String(ChatCopy.mutualFundDeleteDigit, locale: locale),
            onComplete: complete
        )
        .disabled(isSubmitting)
        .onChange(of: pin.isEmpty) { isEmpty in
            if !isEmpty { flow.clearPinError() }
        }
        .onDisappear(perform: didClose)
    }
}

// MARK: - Helpers

private extension MutualFundPINSheet {
    var errorText: String? {
        guard let message = flow.state.pinError else { return nil }
        return message.isEmpty ? String(ChatCopy.mutualFundPinFailed, locale: locale) : message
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
        flow.presentError(error)
    }
}
