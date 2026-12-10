//
//  AmountTextFieldCoordinator.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

import UIKit

/// Delegate `AmountTextField`: setiap ketikan dihitung `AmountFormat`, lalu teks, kursor, dan nilai ditulis
/// sekaligus di sini sebelum ketikan berikutnya diproses. Ketikan beruntun selalu bekerja pada teks terbaru, jadi
/// tidak ada digit yang hilang. Class karena UIKit mewajibkan `NSObject`.
@MainActor
final class AmountTextFieldCoordinator: NSObject, UITextFieldDelegate {
    var format: AmountFormat
    var onChange: (Decimal?) -> Void

    init(format: AmountFormat, onChange: @escaping (Decimal?) -> Void) {
        self.format = format
        self.onChange = onChange
    }

    func textField(
        _ field: UITextField,
        shouldChangeCharactersIn range: NSRange,
        replacementString string: String
    ) -> Bool {
        guard let edit = format.edit(field.text ?? String(), range: range, replacement: string) else { return false }
        field.text = edit.text
        if let position = field.position(from: field.beginningOfDocument, offset: edit.caret) {
            field.selectedTextRange = field.textRange(from: position, to: position)
        }
        onChange(edit.value)
        return false
    }
}
