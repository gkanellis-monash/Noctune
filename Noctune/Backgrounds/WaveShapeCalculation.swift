//
//  WaveShape.swift
//  Noctune
//
//  Created by Georgia Kanellis on 25/8/2025.
//

import SwiftUI

struct WaveShapeCalculation: Shape {
    var startY: CGFloat
    var endY: CGFloat
    var control1: CGPoint
    var control2: CGPoint

    func path(in rect: CGRect) -> Path {
        var path = Path()

        let height = rect.height
        let width = rect.width

        path.move(to: CGPoint(x: 0, y: height * startY))

        path.addCurve(
            to: CGPoint(x: width, y: height * endY),
            control1: CGPoint(x: width * control1.x, y: height * control1.y),
            control2: CGPoint(x: width * control2.x, y: height * control2.y)
        )

        path.addLine(to: CGPoint(x: width, y: height))
        path.addLine(to: CGPoint(x: 0, y: height))
        path.closeSubpath()

        return path
    }
}
