//
//  FileCardKind.swift
//  DesignKit
//
//  Created by Wendra on 12/12/26.
//

/// Jenis file pada `FileCard`; hanya menentukan ikon di kotak merah. Pemakai yang menentukan jenisnya dari file.
public enum FileCardKind: Equatable, Sendable {
    case document
    case image

    var icon: DesignIcon {
        switch self {
        case .document:
            return .document
        case .image:
            return .image
        }
    }
}
