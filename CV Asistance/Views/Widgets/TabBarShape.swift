//
//  TabBarShape.swift
//  CV Asistance
//
//  Created by Omer on 18.08.2025.
//

import Foundation
import SwiftUI

struct TabBarShape: Shape {
    var notchRadius: CGFloat

    func path(in rect: CGRect) -> Path {
        let centerWidth = rect.width / 2

        var path = Path()

        path.move(to: CGPoint(x: 0, y: 0))
        path.addLine(to: CGPoint(x: centerWidth - notchRadius, y: 0))

        path.addArc(center: CGPoint(x: centerWidth, y: 0),
                    radius: notchRadius * 1.25,
                    startAngle: .degrees(180),
                    endAngle: .degrees(0),
                    clockwise: true)

        path.addLine(to: CGPoint(x: rect.width, y: 0))
        path.addLine(to: CGPoint(x: rect.width, y: rect.height))
        path.addLine(to: CGPoint(x: 0, y: rect.height))
        path.closeSubpath()

        return path
    }
}
