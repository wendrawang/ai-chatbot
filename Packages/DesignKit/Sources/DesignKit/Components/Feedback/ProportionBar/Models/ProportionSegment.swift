//
//  ProportionSegment.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI

/// Satu bagian `ProportionBar`: label legenda, nilai persen yang sudah diformat pemakai, porsi (bobot relatif, mis.
/// 94,89), dan warnanya.
public struct ProportionSegment: Identifiable {
    public let id: String
    public let label: String
    public let valueText: String
    public let weight: Double
    public let color: Color

    public init(id: String, label: String, valueText: String, weight: Double, color: Color) {
        self.id = id
        self.label = label
        self.valueText = valueText
        self.weight = weight
        self.color = color
    }
}
