//
//  AmountFieldTests.swift
//  DesignKitTests
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI
import Testing
import UIKit

@testable import DesignKit

/// Field nominal memakai `UITextField` sungguhan: ketikan beruntun tanpa jeda tetap utuh dan nilainya ikut binding.
@MainActor
struct AmountFieldTests {
    /// Delapan ketikan langsung berurutan, tiap ketikan memakai teks dan kursor yang ditulis ketikan sebelumnya.
    @Test
    func rapidTypingKeepsEveryDigit() {
        var value: Decimal?
        let coordinator = AmountTextFieldCoordinator(
            format: AmountFormat(currency: "IDR", locale: Locale(identifier: "id_ID")),
            onChange: { value = $0 }
        )
        let field = UITextField()
        field.delegate = coordinator
        for digit in "88000000" {
            let caret = field.offset(
                from: field.beginningOfDocument, to: field.selectedTextRange?.end ?? field.endOfDocument)
            let isAccepted = coordinator.textField(
                field,
                shouldChangeCharactersIn: NSRange(location: caret, length: .zero),
                replacementString: String(digit)
            )
            #expect(!isAccepted, "coordinator yang menulis teks, bukan UIKit")
        }

        #expect(field.text == "IDR 88.000.000")
        #expect(value == 88_000_000)
    }

    @Test
    func fieldFillsTheWidthWithTheSameHeightAsATextField() throws {
        try FontFace.registerFonts()
        let width: CGFloat = 343
        let amount = UIHostingController(
            rootView: AmountField(value: .constant(nil), currency: "IDR", placeholder: "0")
        )
        .sizeThatFits(in: CGSize(width: width, height: 400))
        let text = UIHostingController(rootView: TextInputField(text: .constant(String()), placeholder: "0"))
            .sizeThatFits(in: CGSize(width: width, height: 400))

        #expect(amount.width == width)
        #expect(abs(amount.height - text.height) <= 2, "\(amount.height) vs \(text.height)")
    }
}
