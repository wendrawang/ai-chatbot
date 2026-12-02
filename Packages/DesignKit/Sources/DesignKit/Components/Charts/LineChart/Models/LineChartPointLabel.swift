//
//  LineChartPointLabel.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

/// Label sumbu X di bawah titik ke-`index` dari `values` `LineChart`, mis. "2 Jan". Teks dari pemakai apa adanya.
public struct LineChartPointLabel: Equatable {
    public let index: Int
    public let text: String

    public init(index: Int, text: String) {
        self.index = index
        self.text = text
    }
}
