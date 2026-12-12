//
//  AmountTextField.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI
import UIKit

/// `UITextField` untuk `AmountField`. Teks dibentuk coordinator setiap ketikan; nilai dari luar (mis. reset) atau
/// format baru (bahasa/mata uang) menulis ulang teks. Nonaktif lewat `.disabled(...)` dari pemakai, dan field yang
/// dinonaktifkan selagi fokus melepas keyboard-nya.
@MainActor
struct AmountTextField: UIViewRepresentable {
    @Environment(\.isEnabled) private var isEnabled
    @Binding var value: Decimal?
    let format: AmountFormat
    let font: UIFont
    let textColor: UIColor
    let accessibilityLabel: String

    func makeUIView(context: Context) -> UITextField {
        let field = UITextField()
        field.delegate = context.coordinator
        field.adjustsFontForContentSizeCategory = false
        field.keyboardType = format.maximumFractionDigits > .zero ? .decimalPad : .numberPad
        field.text = format.text(for: value)
        // Selebar wadah, setinggi satu baris teks; tanpa ini SwiftUI meregangkan field ke tinggi yang ditawarkan.
        field.setContentHuggingPriority(.defaultLow, for: .horizontal)
        field.setContentCompressionResistancePriority(.defaultLow, for: .horizontal)
        field.setContentHuggingPriority(.required, for: .vertical)
        field.setContentCompressionResistancePriority(.required, for: .vertical)
        applyStyle(to: field)
        return field
    }

    func updateUIView(_ field: UITextField, context: Context) {
        let coordinator = context.coordinator
        let isFormatChanged = coordinator.format != format
        coordinator.format = format
        coordinator.onChange = onChange
        applyStyle(to: field)
        guard isFormatChanged || format.value(of: field.text ?? String()) != value else { return }
        field.text = format.text(for: value)
    }

    func makeCoordinator() -> AmountTextFieldCoordinator {
        AmountTextFieldCoordinator(format: format, onChange: onChange)
    }

    static func dismantleUIView(_ field: UITextField, coordinator: AmountTextFieldCoordinator) {
        field.delegate = nil
    }
}

// MARK: - Helpers

private extension AmountTextField {
    var onChange: (Decimal?) -> Void {
        let binding = $value
        return { binding.wrappedValue = $0 }
    }

    func applyStyle(to field: UITextField) {
        field.font = font
        field.textColor = textColor
        field.accessibilityLabel = accessibilityLabel
        field.keyboardType = format.maximumFractionDigits > .zero ? .decimalPad : .numberPad
        guard field.isEnabled != isEnabled else { return }
        field.isEnabled = isEnabled
        guard !isEnabled, field.isFirstResponder else { return }
        field.resignFirstResponder()
    }
}
