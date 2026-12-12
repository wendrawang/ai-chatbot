//
//  TanyaAIBridgeTableStateTests.swift
//  TanyaAITests
//
//  Created by Wendra on 11/12/26.
//

import DesignKit
import Foundation
import Testing

@testable import TanyaAI

/// Isi table halaman chat: input milik halaman diteruskan apa adanya, baris dari state bridge.
@MainActor
struct TanyaAIBridgeTableStateTests {
    @Test
    func pageInputsAndRowsReachTheTable() {
        let bridge = TanyaAIBridge(transport: FakeChatTransport(), hostServices: HostServicesDouble())
        bridge.replaceOrMerge([], conversationID: "chat")
        let rowInputs = ChatRowInputs(locale: Locale(identifier: "id"), colors: DefaultColorConstants())
        let jumpID = UUID()
        let state = bridge.tableState(
            rowInputs: rowInputs,
            latestJumpID: jumpID,
            isEnabled: true,
            isWelcomeAvailable: true,
            isContentInjected: true
        )

        #expect(state.latestJumpID == jumpID)
        #expect(state.rowInputs == rowInputs)
        #expect(state.items == [.welcome(isEnabled: true), .content], "history kosong: welcome lalu konten pemakai")
    }
}
