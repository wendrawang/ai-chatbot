//
//  ProportionBarTests.swift
//  DesignKitTests
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI
import Testing

@testable import DesignKit

/// Lebar bagian sebanding bobotnya; bobot nol atau negatif tidak mengambil ruang.
@MainActor
struct ProportionBarTests {
    @Test
    func fractionsFollowTheWeights() {
        let segments = [segment("a", 5.11), segment("b", 0), segment("c", 94.89)]
        let bar = ProportionBar(title: "Alokasi Aset", segments: segments)
        #expect(abs(bar.fraction(of: segments[0]) - 0.0511) < 0.0001)
        #expect(bar.fraction(of: segments[1]) == .zero)
        #expect(abs(bar.fraction(of: segments[2]) - 0.9489) < 0.0001)
    }

    @Test
    func noWeightsMeansAnEmptyBar() {
        let segments = [segment("a", 0), segment("b", -3)]
        let bar = ProportionBar(title: "Alokasi Aset", segments: segments)
        #expect(segments.allSatisfy { bar.fraction(of: $0) == .zero })
    }
}

// MARK: - Helpers

private extension ProportionBarTests {
    func segment(_ id: String, _ weight: Double) -> ProportionSegment {
        ProportionSegment(id: id, label: id, valueText: "\(weight)%", weight: weight, color: .red)
    }
}
