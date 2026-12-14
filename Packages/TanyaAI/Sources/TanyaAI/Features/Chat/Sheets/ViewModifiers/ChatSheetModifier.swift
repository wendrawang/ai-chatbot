//
//  ChatSheetModifier.swift
//  TanyaAI
//
//  Created by Wendra on 20/11/26.
//

import DesignKit
import SwiftUI

/// Semua bottom sheet halaman chat lewat satu `.bottomSheet(item:)` DesignKit di root halaman, supaya latar gelap
/// menutupi header dan composer: pilihan sumber lampiran lalu picker sistem untuk sumber yang dipilih, dan konfirmasi
/// End Session. Picker sistem tetap `.sheet` karena itu layar milik iOS, bukan isi sheet DesignKit. Keduanya terikat ke
/// sesi agen saat dibuka; sheet dan picker yang sudah tidak berlaku ditutup sendiri: lampiran saat agen tidak melayani
/// lagi atau sesinya berganti (mis. reconnect ke percakapan lain yang juga dilayani agen), konfirmasi saat bar sesi
/// agen hilang atau sesinya berganti, supaya lampiran atau Yes tidak terbawa ke sesi lain.
@MainActor
struct ChatSheetModifier: ViewModifier {
    @Environment(\.locale) private var locale
    @Binding private var sheet: ChatSheet?
    @ObservedObject private var bridge: TanyaAIBridge
    /// Picker sistem yang sedang terbuka; nil = tertutup.
    @State private var source: ChatAttachmentSource?
    /// Izin picker yang masih berlaku. Callback picker membawa izinnya sendiri dan dicek ke penjaga ini. Disimpan
    /// sebagai state karena callback picker sistem memegang salinan modifier dari saat picker dibuka; state selalu
    /// dibaca dari nilai terbaru, jadi hasil picker lama (mis. foto yang masih dimuat) tidak lolos setelah picker sesi
    /// lain dibuka, atau setelah akses lampiran dicabut lalu dibuka lagi di sesi yang sama.
    @State private var pickerGate = AttachmentPickerGate()
    /// Sesi agen yang sedang melayani, tempat lampiran boleh dipilih; nil = lampiran tidak tersedia.
    private let attachmentSession: AgentSessionKey?
    /// Antrean atau sesi agen yang barnya tampil; nil = bar tidak tampil.
    private let leaveSession: AgentSessionKey?
    private let onPick: (URL, AgentSessionKey) -> Void
    /// Lampiran ditolak (format atau ukuran) dari picker sesi yang masih berlaku.
    private let onReject: (ChatAttachmentRejection) -> Void
    private let onLeave: (AgentSessionKey) -> Void
    /// Gerbang sheet kartu milik halaman, untuk PIN setelah konfirmasi disetujui.
    private let onOpen: (ChatSheet) -> Void

    init(
        sheet: Binding<ChatSheet?>,
        bridge: TanyaAIBridge,
        attachmentSession: AgentSessionKey?,
        leaveSession: AgentSessionKey?,
        onPick: @escaping (URL, AgentSessionKey) -> Void,
        onReject: @escaping (ChatAttachmentRejection) -> Void,
        onLeave: @escaping (AgentSessionKey) -> Void,
        onOpen: @escaping (ChatSheet) -> Void
    ) {
        _sheet = sheet
        _bridge = ObservedObject(wrappedValue: bridge)
        self.attachmentSession = attachmentSession
        self.leaveSession = leaveSession
        self.onPick = onPick
        self.onReject = onReject
        self.onLeave = onLeave
        self.onOpen = onOpen
    }

    func body(content: Content) -> some View {
        content
            .bottomSheet(
                item: $sheet,
                closeLabel: String(ChatCopy.sheetClose, locale: locale),
                isDismissable: isDismissable
            ) { sheetContent($0) }
            .sheet(item: $source) { picker($0) }
            .onChange(of: attachmentSession) { closeStale(attachmentSession: $0, leaveSession: leaveSession) }
            .onChange(of: leaveSession) { closeStale(attachmentSession: attachmentSession, leaveSession: $0) }
            .onChange(of: bridge.conversationID) { _ in closeIntentSheet() }
            .onChange(of: isIntentCompleted) { isCompleted in
                if isCompleted { closeIntentSheet() }
            }
            .onDisappear(perform: closePage)
    }

    @ViewBuilder
    private func sheetContent(_ sheet: ChatSheet) -> some View {
        switch sheet {
        case .attachment(let session):
            AttachmentSourceSheet { choose($0, for: session) }
        case .leaveAgent(let session):
            ConfirmationPrompt(
                title: String(ChatCopy.leaveAgentConfirmTitle, locale: locale),
                message: String(ChatCopy.leaveAgentConfirmMessage, locale: locale),
                confirmTitle: String(ChatCopy.leaveAgentConfirm, locale: locale),
                cancelTitle: String(ChatCopy.leaveAgentCancel, locale: locale),
                onConfirm: { confirmLeave(session) },
                onCancel: close
            )
        case .referenceLetterChoices(let id, _), .referenceLetterPIN(let id):
            if let form = bridge.referenceLetters[id] {
                ReferenceLetterSheetContent(
                    form: form,
                    activeSheet: $sheet,
                    item: sheet,
                    isSubmitting: bridge.isSubmittingReferenceLetter(messageID: id),
                    onSubmit: { try await bridge.submitReferenceLetter(pin: $0, messageID: id) }
                )
            }
        case .mutualFundChoices(let id, _), .mutualFundTerms(let id), .mutualFundConfirmation(let id),
            .mutualFundPIN(let id):
            if let flow = bridge.mutualFunds[id] {
                MutualFundSheetContent(
                    flow: flow,
                    activeSheet: $sheet,
                    item: sheet,
                    isSubmitting: bridge.isSubmittingMutualFund(messageID: id),
                    onSubmit: { try await bridge.submitMutualFund(pin: $0, messageID: id) },
                    onValidated: { onOpen(.mutualFundPIN(messageID: id)) }
                )
            }
        }
    }

    /// Sheet PIN terkunci selama host memeriksa PIN.
    private var isDismissable: Bool {
        guard let sheet else { return true }
        return !bridge.isLocked(sheet)
    }

    private var isIntentCompleted: Bool {
        guard let sheet else { return false }
        return sheet.afterIntentCompletion(in: bridge.messages) == nil
    }

    /// Izin picker ditangkap saat callback dibuat, bukan dibaca saat hasilnya tiba.
    @ViewBuilder
    private func picker(_ source: ChatAttachmentSource) -> some View {
        let grant = pickerGate.grant
        switch source {
        case .gallery:
            PhotoAttachmentPicker(
                onPick: { deliver($0, from: grant) },
                onReject: { reject($0, from: grant) },
                onDismiss: closePicker
            )
        case .file:
            DocumentAttachmentPicker(
                onPick: { deliver($0, from: grant) },
                onReject: { reject($0, from: grant) },
                onDismiss: closePicker
            )
        }
    }
}

// MARK: - Helpers

private extension ChatSheetModifier {
    /// Sheet ditutup lalu picker sistem dibuka untuk sumber yang diketuk, terikat ke sesi sheet-nya.
    func choose(_ source: ChatAttachmentSource, for session: AgentSessionKey) {
        sheet = nil
        pickerGate.open(for: session)
        self.source = source
    }

    /// File dari picker yang izinnya sudah tidak berlaku (sesi berganti atau berakhir, akses lampiran sempat dicabut,
    /// termasuk saat picker sesi lain sudah dibuka) dibuang, tidak diteruskan. Sesi asal picker ikut diteruskan karena
    /// callback bisa selesai sebelum `onChange` mencabut izinnya; bridge mencocokkannya dengan sesi yang aktif.
    func deliver(_ file: URL, from grant: AttachmentPickerGrant?) {
        guard let grant, pickerGate.accepts(grant) else {
            return FileManager.default.discardChatAttachment(at: file)
        }
        onPick(file, grant.session)
    }

    /// Yes: sheet ditutup, `leave-agent` untuk antrean atau sesi saat End Session diketuk (dicek ulang bridge).
    func confirmLeave(_ session: AgentSessionKey) {
        sheet = nil
        onLeave(session)
    }

    func close() {
        sheet = nil
    }

    /// Penolakan diteruskan ke snackbar halaman chat; sheet sumber tidak dibuka lagi (keputusan user). Diabaikan bila
    /// sesi agen sudah berganti atau berakhir selama picker tampil, sama seperti file yang lolos.
    func reject(_ rejection: ChatAttachmentRejection, from grant: AttachmentPickerGrant?) {
        guard pickerGate.accepts(grant) else { return }
        onReject(rejection)
    }

    func closeIntentSheet() {
        sheet = sheet?.afterConversationChange()
    }

    func closePicker() {
        source = nil
    }

    /// Halaman chat ditutup: izin picker dicabut dan picker ditutup, jadi file yang masih disalin tidak diteruskan
    /// (dibuang di `deliver`).
    func closePage() {
        closeIntentSheet()
        if pickerGate.revoke(unlessFor: nil) {
            source = nil
        }
    }

    /// Akses lampiran dicabut (sesi agen berakhir atau berganti, koneksi ditutup, atau host menonaktifkan halaman):
    /// picker sistem dan sheet milik akses lama ikut ditutup, supaya lampiran tidak terpilih di mode bot, di sesi lain,
    /// atau lewat picker lama setelah akses dibuka lagi, dan Yes tidak mengakhiri sesi lain.
    func closeStale(attachmentSession: AgentSessionKey?, leaveSession: AgentSessionKey?) {
        if pickerGate.revoke(unlessFor: attachmentSession) {
            source = nil
        }
        guard let sheet, !sheet.isCurrent(attachmentSession: attachmentSession, leaveSession: leaveSession) else {
            return
        }
        self.sheet = nil
    }
}
