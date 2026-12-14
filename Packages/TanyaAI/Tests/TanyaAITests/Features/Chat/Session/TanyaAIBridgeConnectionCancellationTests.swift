//
//  TanyaAIBridgeConnectionCancellationTests.swift
//  TanyaAI
//
//  Created by Wendra on 13/12/26.
//

import Foundation
import Testing

@testable import TanyaAI

/// Halaman ditutup selama reconnect: koneksi yang sudah dibatalkan tidak lagi mengirim request ke host.
@MainActor
@Suite(.serialized)
struct TanyaAIBridgeConnectionCancellationTests {
    /// Halaman ditutup saat respons history pertama (yang masih punya `next_before`) ditunggu: halaman berikutnya tidak
    /// diminta dan daftar pesan tidak berubah. Pembatalan tepat selama decode (`Task.detached`) tidak diuji di sini
    /// karena hanya bisa lewat timing atau hook di kode production.
    @Test
    func closingThePageStopsHistoryPagination() async {
        let transport = FakeChatTransport()
        // Halaman ketiga mengakhiri pagination, jadi request berlebih terlihat sebagai `history:7`, bukan loop.
        transport.historyPages = [
            WireFixture.history([2, 1]), WireFixture.history([8, 7], nextBefore: "7"), WireFixture.history([6, 5, 2])
        ]
        let bridge = TanyaAIBridge(transport: transport, onSessionExpired: nil, sleep: { _ in })
        let page = Task { await bridge.run() }
        await waitUntil { bridge.connection == .live }
        transport.isHoldingHistory = true
        transport.drop()
        await waitUntil { transport.isHistoryHeld }
        page.cancel()

        transport.releaseHistory()
        await page.value
        #expect(transport.calls.filter { $0.hasPrefix("history") } == ["history:latest", "history:latest"])
        #expect(bridge.messages.map(\.seq) == [1, 2])
    }
}
