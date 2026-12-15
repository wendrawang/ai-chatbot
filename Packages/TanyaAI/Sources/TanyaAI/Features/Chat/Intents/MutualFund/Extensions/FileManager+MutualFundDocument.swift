//
//  FileManager+MutualFundDocument.swift
//  TanyaAI
//
//  Created by Wendra on 15/12/26.
//

import Foundation

extension FileManager {
    /// Menulis isi dokumen dari host sebagai `fileName` di folder unik di dalam `folder`, supaya dokumen bernama sama
    /// dari kartu lain tidak saling menimpa dan ikut terhapus bersama `folder`. Gagal = folder unik itu dibuang lagi.
    func saveMutualFundDocument(_ data: Data, named fileName: String, into folder: URL) throws -> URL {
        let documentFolder = folder.appendingPathComponent(UUID().uuidString, isDirectory: true)
        try createDirectory(at: documentFolder, withIntermediateDirectories: true)
        let file = documentFolder.appendingPathComponent(fileName)
        do {
            try data.write(to: file, options: .completeFileProtection)
        } catch {
            try? removeItem(at: documentFolder)
            throw error
        }
        return file
    }
}
