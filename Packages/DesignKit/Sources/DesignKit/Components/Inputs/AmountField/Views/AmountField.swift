//
//  AmountField.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI
import UIKit

/// Field nominal satu baris seperti `TextInputField`: label di atas, `error` merah di bawah, placeholder saat kosong.
/// Kode mata uang dan pemisah ribuan/desimal mengikuti `@Environment(\.locale)` dan ditulis selagi diketik
/// ("IDR 1.500,50" bahasa Indonesia, "IDR 1,500.50" bahasa Inggris). Nilai berupa `Decimal`, nil = kosong.
/// Ketikan diproses `UITextField` sendiri, bukan `TextField` SwiftUI, supaya format yang ditulis balik tidak
/// menghilangkan ketikan beruntun. Nonaktif lewat `.disabled(...)` dari pemakai.
@MainActor
public struct AmountField: View {
    @Environment(\.designColors) private var colors
    @Environment(\.locale) private var locale
    @Binding private var value: Decimal?
    private let label: String?
    private let currency: String
    private let placeholder: String
    private let error: String?
    private let maximumFractionDigits: Int

    public init(
        label: String? = nil,
        value: Binding<Decimal?>,
        currency: String,
        placeholder: String,
        error: String? = nil,
        maximumFractionDigits: Int = AmountFormat.defaultFractionDigits
    ) {
        self.label = label
        self._value = value
        self.currency = currency
        self.placeholder = placeholder
        self.error = error
        self.maximumFractionDigits = maximumFractionDigits
    }

    public var body: some View {
        FieldFrame(label: label, error: error) {
            ZStack(alignment: .leading) {
                hint
                input
            }
            .fieldBox(isInvalid: error != nil)
        }
    }

    @ViewBuilder
    private var hint: some View {
        if value == nil {
            Text(placeholder)
                .designFont(.field)
                .foregroundColor(colors.colorsTextSecondary)
                .lineLimit(CustomTextLines.fieldInput)
                .accessibilityHidden(true)
                .allowsHitTesting(false)
        }
    }

    private var input: some View {
        AmountTextField(
            value: $value,
            format: AmountFormat(currency: currency, locale: locale, maximumFractionDigits: maximumFractionDigits),
            font: DesignFontRole.field.uiFont,
            textColor: UIColor(colors.colorsTextPrimaryDark),
            accessibilityLabel: label ?? placeholder
        )
    }
}
