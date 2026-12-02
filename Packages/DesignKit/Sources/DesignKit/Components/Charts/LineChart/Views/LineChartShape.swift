//
//  LineChartShape.swift
//  DesignKit
//
//  Created by Wendra on 2/12/26.
//

import SwiftUI

/// Garis `values` berjarak sama dari kiri ke kanan; nilai `range.lowerBound` di tepi bawah dan `upperBound` di tepi
/// atas. `isClosed` menutup garis ke tepi bawah untuk area isian. Satu nilai = garis datar selebar wadah; rentang nol =
/// garis di tengah. Tanpa nilai = path kosong.
struct LineChartShape: Shape {
    let values: [Double]
    let range: ClosedRange<Double>
    let isClosed: Bool

    func path(in rect: CGRect) -> Path {
        var path = Path()
        let points = points(in: rect)
        guard let first = points.first, let last = points.last else { return path }
        path.move(to: first)
        points.dropFirst().forEach { path.addLine(to: $0) }
        guard isClosed else { return path }
        path.addLine(to: CGPoint(x: last.x, y: rect.maxY))
        path.addLine(to: CGPoint(x: first.x, y: rect.maxY))
        path.closeSubpath()
        return path
    }

    /// Titik pada `rect`; satu nilai digandakan ke tepi kiri dan kanan supaya tetap terlihat sebagai garis.
    func points(in rect: CGRect) -> [CGPoint] {
        guard let lastIndex = values.indices.last else { return [] }
        guard lastIndex > .zero else {
            let flatY = position(of: values[lastIndex], in: rect)
            return [CGPoint(x: rect.minX, y: flatY), CGPoint(x: rect.maxX, y: flatY)]
        }
        return values.enumerated().map { index, value in
            let pointX = rect.minX + rect.width * CGFloat(index) / CGFloat(lastIndex)
            return CGPoint(x: pointX, y: position(of: value, in: rect))
        }
    }
}

// MARK: - Helpers

extension LineChartShape {
    /// Jarak dari tepi atas `rect` untuk `value`; dipakai juga label sumbu Y supaya sejajar dengan garis.
    static func position(of value: Double, in rect: CGRect, range: ClosedRange<Double>) -> CGFloat {
        let span = range.upperBound - range.lowerBound
        guard span > .zero else { return rect.midY }
        let ratio = (min(max(value, range.lowerBound), range.upperBound) - range.lowerBound) / span
        return rect.maxY - rect.height * CGFloat(ratio)
    }
}

private extension LineChartShape {
    func position(of value: Double, in rect: CGRect) -> CGFloat {
        Self.position(of: value, in: rect, range: range)
    }
}
