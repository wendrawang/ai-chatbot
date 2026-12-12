//
//  ChatScreen.swift
//  TanyaAI
//
//  Created by Wendra on 15/10/26.
//

import DesignKit
import QuickLook
import SwiftUI

/// Halaman chat: fitur ini memiliki header-nya sendiri, draft hidup di `ComposerSection`, dan `content` disisipkan
/// pemakai. `welcome` (dari BE) hanya tampil bila history kosong; sebelum history pertama selesai, loading di tengah.
/// Shortcut yang diketuk dikirim lewat `bridge` seperti chat. Selama halaman tampil, `bridge` tersambung ke gateway.
/// Setelah kirim, bubble pertanyaan langsung tampil dan tombol menjadi stop sampai jawaban selesai; shortcut nonaktif
/// selama menunggu.
@MainActor
public struct ChatScreen<Content: View>: View {
    @Environment(\.locale) private var locale
    @Environment(\.dismiss) private var dismiss
    @Environment(\.designColors) private var colors
    @ObservedObject private var bridge: TanyaAIBridge
    @State private var scrollProgress = CGFloat.zero
    @State private var isLatestVisible = true
    @State private var latestJumpID: UUID?
    /// Bottom sheet yang sedang tampil; nil = tertutup.
    @State private var sheet: ChatSheet?
    @State private var snackbar: SnackbarMessage?
    /// Salinan lokal lampiran yang dibuka "Lihat Detail" di QuickLook; nil = tertutup.
    @State private var previewedFile: URL?
    private let isEnabled: Bool
    private let welcome: WelcomeContent?
    private let onBack: (() -> Void)?
    private let onOpenLink: (String) -> Void
    private let onSheetChange: ((Bool) -> Void)?
    private let content: Content

    public init(
        isEnabled: Bool = true, welcome: WelcomeContent? = nil, bridge: TanyaAIBridge,
        onBack: (() -> Void)? = nil, onOpenLink: @escaping (String) -> Void = { _ in },
        onSheetChange: ((Bool) -> Void)? = nil, @ViewBuilder content: () -> Content
    ) {
        _bridge = ObservedObject(wrappedValue: bridge)
        self.isEnabled = isEnabled
        self.welcome = welcome
        self.onBack = onBack
        self.onOpenLink = onOpenLink
        self.onSheetChange = onSheetChange
        self.content = content()
    }

    public var body: some View {
        ScreenScaffold(
            title: String(ChatCopy.title, locale: locale),
            backLabel: String(ChatCopy.back, locale: locale),
            // Selama bar sesi agen tampil daftar mulai di bawah bar, jadi efek scroll header tidak dipakai.
            scrollProgress: isBannerVisible ? .zero : scrollProgress, onBack: close,
            content: { conversation(headerHeight: $0) }, trailing: { EmptyView() },
            footer: { composer },
            background: { ChatBackground() }
        )
        .overlay { loadingIndicator }
        .quickLookPreview($previewedFile)
        .modifier(
            ChatSheetModifier(
                sheet: $sheet,
                bridge: bridge,
                attachmentSession: attachmentSession,
                leaveSession: isBannerVisible ? bridge.agentSessionKey : nil,
                onPick: attach,
                onReject: { snackbar = SnackbarMessage(rejection: $0, locale: locale) },
                onLeave: leave
            )
        )
        // Swipe-back milik navigasi host, jadi host yang menahannya selama sheet terbuka.
        .onChange(of: sheet != nil) { onSheetChange?($0) }
        .task(id: isEnabled) { bridge.isHostEnabled = isEnabled }
        // Dibatalkan otomatis saat halaman hilang; tampil lagi = init ulang dan mengejar history.
        .task { await bridge.run() }
    }

    /// Bar sesi agen menempel di bawah header dan daftar mulai di bawahnya; snackbar menutupi bar itu.
    private func conversation(headerHeight: CGFloat) -> some View {
        let topInset = isBannerVisible ? .zero : headerHeight
        return VStack(spacing: .zero) {
            agentSessionBanner(headerHeight: headerHeight)
            ChatTable(
                state: tableState, headerHeight: topInset, actions: rowActions,
                onScrollProgress: { scrollProgress = $0 }, onLatestVisibilityChange: { isLatestVisible = $0 },
                row: listRow
            )
            .overlay(alignment: .bottom) {
                if !isLatestVisible { LatestMessageButton(onTap: showLatest) }
            }
        }
        .overlay(alignment: .top) { Snackbar(message: $snackbar).padding(.top, headerHeight) }
    }

    @ViewBuilder
    private func agentSessionBanner(headerHeight: CGFloat) -> some View {
        if isBannerVisible {
            // End Session dikonfirmasi dulu di bottom sheet.
            AgentSessionBanner(onEnd: { sheet = .leaveAgent(bridge.agentSessionKey) })
                .disabled(!isEnabled || bridge.isLeavingAgent)
                .padding(.top, headerHeight)
        }
    }

    /// Baris table tidak mewarisi environment halaman, jadi nilainya dipasang di sini. `id` mencegah state view
    /// terbawa saat sel dipakai ulang untuk pesan lain.
    private func listRow(_ item: ChatListItem, actions: ChatRowActions) -> some View {
        ChatListRow(
            item: item,
            welcome: welcome,
            content: content,
            actions: actions,
            referenceLetter: bridge.referenceLetter(for: item),
            isReferenceLetterEnabled: bridge.isReferenceLetterEnabled(for: item),
            onSheet: { candidate in
                guard isEnabled, bridge.isReady else { return }
                sheet = candidate.afterReferenceLetterCompletion(in: bridge.messages)
            }
        )
        .id(item.id)
        .designColors(colors)
        .environment(\.locale, locale)
    }

    /// Hanya saat pertama dibuka; menyambung ulang tidak menutupi pesan yang sudah tampil. Gagal permanen
    /// menghentikan loading; error ditampilkan host lewat `onConnectionFailed`/`onSessionExpired`.
    @ViewBuilder
    private var loadingIndicator: some View {
        if bridge.isLoadingHistory {
            LoadingIndicator()
                .accessibilityIdentifier(ChatElementIdentifier.loading)
        }
    }

    private var composer: some View {
        ComposerSection(
            isEnabled: isEnabled && bridge.isReady,
            isInputEnabled: !bridge.isSwitchingToAgent,
            phase: bridge.turnPhase,
            onSend: send,
            onStop: stop,
            onAttach: attachAction,
            onTyping: typingChanged
        )
    }
}

// MARK: - Helpers

private extension ChatScreen {
    var isBannerVisible: Bool { bridge.isAgentSessionBannerVisible }

    /// Sesi tempat lampiran boleh dipilih (lihat `TanyaAIBridge.attachmentSession(isEnabled:)`).
    var attachmentSession: AgentSessionKey? { bridge.attachmentSession(isEnabled: isEnabled) }

    var rowActions: ChatRowActions {
        ChatRowActions(
            onOpenLink: onOpenLink,
            onSelectShortcut: select,
            onSelectFollowUp: selectFollowUp,
            onLeaveAgentQueue: leaveAgent,
            onOpenAttachment: { previewedFile = $0 },
            onRetryAttachment: { clientMessageID in
                // Host menonaktifkan halaman = tidak ada kiriman ulang walau aksi kartu terpanggil.
                guard isEnabled else { return }
                bridge.retryAttachment(clientMessageID)
            }
        )
    }

    var tableState: ChatTableState {
        ChatTableState(
            items: bridge.listItems(
                isEnabled: isEnabled,
                isWelcomeAvailable: welcome != nil,
                isContentInjected: Content.self != EmptyView.self
            ),
            sentQuestionID: bridge.latestSentQuestionID,
            incomingMessageID: bridge.incomingContentID(latestNotice: bridge.visibleLiveAgentNotices.last),
            latestJumpID: latestJumpID,
            historyPhase: bridge.historyPhase,
            rowInputs: ChatRowInputs(welcome: welcome, locale: locale, colors: colors),
            referenceLetterLayouts: bridge.referenceLetterLayouts
        )
    }
}

// MARK: - Actions

private extension ChatScreen {
    func close() {
        guard let onBack else { return dismiss() }
        onBack()
    }

    /// True bila bubble pertanyaan tampil; false = ditolak dan draft tetap.
    func send(_ text: String) -> Bool {
        bridge.send(text) != nil
    }

    /// Menghentikan jawaban yang sedang berjalan; kunci dibuka oleh `turn_end` dari stream.
    func stop() {
        Task { [bridge] in await bridge.cancelTurn() }
    }

    /// Tombol panah: kembali ke pesan terbaru yang sebenarnya, juga saat pertanyaan sedang parkir.
    func showLatest() {
        latestJumpID = UUID()
    }

    /// Saran lanjutan dikirim sebagai chat, sama seperti shortcut.
    func selectFollowUp(_ question: String) {
        bridge.send(question)
    }

    /// Draft composer berisi atau kosong; diteruskan ke agen sebagai sinyal mengetik.
    func typingChanged(_ isTyping: Bool) {
        bridge.userTypingChanged(isTyping)
    }

    /// "Batalkan" di dalam kartu antre: antrean yang tampil saat diketuk.
    func leaveAgent() {
        leave(bridge.agentSessionKey)
    }

    /// Batalkan atau Yes di konfirmasi End Session; bridge mengecek ulang `session` tepat sebelum request.
    func leave(_ session: AgentSessionKey) {
        Task { [bridge] in await bridge.leaveAgent(from: session) }
    }

    /// Lampiran (PDF/gambar) hanya bila `attachmentSession` ada; nil = tombol tidak tampil. Ketuk = sheet Galeri/File.
    var attachAction: (() -> Void)? {
        guard attachmentSession != nil else { return nil }
        return { sheet = .attachment(bridge.agentSessionKey) }
    }

    /// File pilihan nasabah langsung tampil sebagai kartu lampiran lalu dikirim; salinannya dibuang bridge.
    func attach(_ file: URL, from session: AgentSessionKey) {
        bridge.sendAttachment(ChatAttachmentFile(url: file), from: session)
    }

    /// Shortcut dikirim sebagai chat; bubble pertanyaan langsung tampil.
    func select(_ shortcut: WelcomeShortcut) {
        bridge.send(shortcut.prompt)
    }
}
