//
//  Array+LiveAgentNotice.swift
//  TanyaAI
//
//  Created by Wendra on 10/11/26.
//

extension Array where Element == ChatListItem {
    /// Kartu live agent di posisi `seq`-nya: tepat setelah pesan terakhir yang lebih awal, jadi tetap di hari pesan
    /// itu. Tanpa pesan yang lebih awal, kartu di awal daftar. Tombol batal ada di dalam kartu antre.
    func inserting(_ notices: [LiveAgentNotice], isLeaveEnabled: Bool) -> [ChatListItem] {
        guard !notices.isEmpty else { return self }
        let anchors = Dictionary(grouping: notices) { anchorIndex(for: $0) }
        var result = noticeItems(anchors[nil] ?? [], isLeaveEnabled: isLeaveEnabled)
        for (index, item) in enumerated() {
            result.append(item)
            result += noticeItems(anchors[index] ?? [], isLeaveEnabled: isLeaveEnabled)
        }
        return result
    }
}

// MARK: - Helpers

private extension Array where Element == ChatListItem {
    /// `<=`: kartu dari history memakai `seq` pesan yang ditutupnya, jadi tampil tepat setelah pesan itu. Kartu dari
    /// stream tidak pernah sama dengan `seq` pesan karena berbagi satu urutan.
    func anchorIndex(for notice: LiveAgentNotice) -> Int? {
        lastIndex { $0.didPrecede(notice) }
    }

    func noticeItems(_ notices: [LiveAgentNotice], isLeaveEnabled: Bool) -> [ChatListItem] {
        notices.map { .liveAgentNotice($0, isLeaveEnabled: $0.kind == .connecting && isLeaveEnabled) }
    }
}

private extension ChatListItem {
    /// Item ini lebih awal dari kartu, jadi kartu boleh ditaruh setelahnya. Pertanyaan lokal yang masih dikirim
    /// dianggap paling baru sampai ack memberi `seq`. Kiriman gagal, dan kiriman terkirim yang ack-nya tanpa `seq`,
    /// tidak pernah mendapat `seq`, jadi memakai posisi kirimnya: kartu yang datang sesudah dikirim (mis. sesi agen
    /// berakhir) tampil di bawahnya, bukan di atasnya.
    func didPrecede(_ notice: LiveAgentNotice) -> Bool {
        guard case .message(let row, _) = self else { return false }
        switch row {
        case .message(let message):
            return message.seq <= notice.seq
        case .local(let question):
            if let seq = question.seq { return seq <= notice.seq }
            guard !question.isSending else { return notice.seq == .max }
            return (question.afterSeq ?? .min) < notice.seq
        }
    }
}
