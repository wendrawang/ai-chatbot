//
//  AttachmentPickerGrant.swift
//  TanyaAI
//
//  Created by Wendra on 30/11/26.
//

import Foundation

/// Izin satu picker lampiran: sesi agen saat picker dibuka dan identitas akses lampiran saat itu. Identitasnya diganti
/// setiap akses lampiran dicabut, jadi hasil picker lama tetap ditolak walau akses dibuka lagi di sesi agen yang sama.
struct AttachmentPickerGrant: Equatable {
    let session: AgentSessionKey
    let accessID: UUID
}
