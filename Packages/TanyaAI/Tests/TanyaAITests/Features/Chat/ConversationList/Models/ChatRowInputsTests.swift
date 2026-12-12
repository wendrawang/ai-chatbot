//
//  ChatRowInputsTests.swift
//  TanyaAITests
//
//  Created by Wendra on 9/12/26.
//

import DesignKit
import Foundation
import Testing

@testable import TanyaAI

/// Palette dibandingkan lewat tipenya: tema yang sama tidak membangun ulang baris, tema lain membangun ulang.
@MainActor
struct ChatRowInputsTests {
    private let locale = Locale(identifier: "id")

    @Test
    func samePaletteKeepsTheRows() {
        let current = ChatRowInputs(locale: locale, colors: DefaultColorConstants())
        let next = ChatRowInputs(locale: locale, colors: DefaultColorConstants())
        #expect(current == next)
    }

    @Test
    func anotherPaletteRebuildsTheRows() {
        let current = ChatRowInputs(locale: locale, colors: DefaultColorConstants())
        let next = ChatRowInputs(locale: locale, colors: PremierColorConstants())
        #expect(current != next)
    }
}
