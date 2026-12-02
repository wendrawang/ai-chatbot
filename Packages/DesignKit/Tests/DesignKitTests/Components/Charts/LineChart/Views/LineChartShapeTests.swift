//
//  LineChartShapeTests.swift
//  DesignKitTests
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI
import Testing

@testable import DesignKit

/// Titik tersebar rata dari kiri ke kanan; batas bawah rentang di tepi bawah, batas atas di tepi atas.
struct LineChartShapeTests {
    private let rect = CGRect(x: 0, y: 0, width: 300, height: 100)

    @Test
    func valuesSpreadAcrossTheWidthAndRange() {
        let shape = LineChartShape(values: [10, 20, 15], range: 10...20, isClosed: false)
        #expect(shape.points(in: rect) == [CGPoint(x: 0, y: 100), CGPoint(x: 150, y: 0), CGPoint(x: 300, y: 50)])
    }

    @Test
    func valuesOutsideTheRangeStayInsideTheChart() {
        let shape = LineChartShape(values: [0, 30], range: 10...20, isClosed: false)
        #expect(shape.points(in: rect).map(\.y) == [100, 0])
    }

    @Test
    func singleOrFlatValuesStillDrawALine() {
        let single = LineChartShape(values: [5], range: 5...5, isClosed: false)
        #expect(single.points(in: rect) == [CGPoint(x: 0, y: 50), CGPoint(x: 300, y: 50)])
        let empty = LineChartShape(values: [], range: 0...1, isClosed: true)
        #expect(empty.path(in: rect).isEmpty)
    }

    @Test
    func closedShapeReachesTheBottomEdge() {
        let shape = LineChartShape(values: [10, 20], range: 10...20, isClosed: true)
        #expect(shape.path(in: rect).boundingRect == rect)
    }
}
