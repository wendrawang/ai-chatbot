//
//  AttachmentPickerGateTests.swift
//  TanyaAITests
//
//  Created by Wendra on 30/11/26.
//

import Testing

@testable import TanyaAI

/// Hasil picker lampiran hanya diteruskan selama izin picker-nya masih berlaku.
struct AttachmentPickerGateTests {
    private let session = AgentSessionKey(conversationID: "a", queueStartSeq: 4)
    private let otherSession = AgentSessionKey(conversationID: "b", queueStartSeq: 4)

    @Test
    func resultOfTheOpenPickerIsAccepted() {
        var gate = AttachmentPickerGate()
        #expect(!gate.accepts(nil))
        gate.open(for: session)
        #expect(gate.accepts(gate.grant))
        let isRevoked = gate.revoke(unlessFor: session)
        #expect(!isRevoked, "sesi yang sama tidak mencabut izin")
        #expect(gate.accepts(gate.grant))
    }

    /// Picker A masih menyalin, akses dicabut (host nonaktif), dibuka lagi, lalu picker B di sesi yang sama:
    /// hasil A ditolak, hasil B diterima.
    @Test
    func oldPickerIsRejectedAfterAccessReturnsInTheSameSession() throws {
        var gate = AttachmentPickerGate()
        gate.open(for: session)
        let oldGrant = try #require(gate.grant)
        let isRevoked = gate.revoke(unlessFor: nil)
        #expect(isRevoked, "host menonaktifkan halaman")
        #expect(!gate.accepts(oldGrant))

        gate.open(for: session)
        #expect(!gate.accepts(oldGrant))
        #expect(gate.accepts(gate.grant))
    }

    @Test
    func sessionChangeRevokesTheGrant() throws {
        var gate = AttachmentPickerGate()
        gate.open(for: session)
        let oldGrant = try #require(gate.grant)
        let isRevoked = gate.revoke(unlessFor: otherSession)
        #expect(isRevoked)
        #expect(gate.grant == nil)
        #expect(!gate.accepts(oldGrant))
        let isRevokedAgain = gate.revoke(unlessFor: nil)
        #expect(!isRevokedAgain, "tanpa izin tidak ada yang dicabut")
    }
}
