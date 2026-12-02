//
//  MutualFundAxisLabel.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

import Foundation

/// Satu label sumbu Y dari `labelY` BE: teks apa adanya (mis. "1.300") dan angkanya, yang dibaca host dari teks itu
/// dengan format angka bahasa respons. Angka menentukan tinggi label dan rentang grafik.
public struct MutualFundAxisLabel: Equatable, Sendable {
    public let value: Decimal
    public let text: String

    public init(value: Decimal, text: String) {
        self.value = value
        self.text = text
    }
}
