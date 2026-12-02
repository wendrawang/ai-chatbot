//
//  MutualFundReply.swift
//  TanyaAITests
//
//  Created by Wendra on 2/12/26.
//

/// Satu jawaban service tiruan yang tiba setelah `delay` nanodetik, untuk meniru request yang berjalan lama.
struct MutualFundReply<Value> {
    let delay: UInt64
    let result: Result<Value, Error>
}
