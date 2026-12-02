//
//  LineChartValueLabel.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

/// Label sumbu Y setinggi `value` pada rentang `LineChart`, mis. "1.300". Teks dari pemakai apa adanya; label tidak
/// harus tersebar rata.
public struct LineChartValueLabel: Equatable {
    public let value: Double
    public let text: String

    public init(value: Double, text: String) {
        self.value = value
        self.text = text
    }
}
