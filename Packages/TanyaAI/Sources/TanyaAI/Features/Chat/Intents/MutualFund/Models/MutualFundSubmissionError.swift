//
//  MutualFundSubmissionError.swift
//  TanyaAI
//
//  Created by Wendra on 2/12/26.
//

/// Kegagalan setelah PIN dikirim, dipetakan host. `pinVerification` menahan sheet PIN dengan pesan dari host;
/// `acknowledgement` menutup sheet PIN lalu host menampilkan error miliknya, sama seperti Surat Referensi.
public enum MutualFundSubmissionError: Error, Equatable {
    case pinVerification(message: String?)
    case acknowledgement(message: String?)
}
