import Foundation
import SwiftUI
import LifeSquaresKit
import TimeCore

struct GoalBackground: View {
    let color: GoalColor
    let isTwoColor: Bool

    var body: some View {
        ZStack {
            if isTwoColor {
                TwoColorMesh(color: color)
                    .transition(.opacity)
            } else {
                singleColorMesh
                    .transition(.opacity)
            }
        }
    }

    private var singleColorMesh: some View {
        MeshGradient(
            width: 3, height: 3,
            points: [
                [0, 0],   [0.5, 0],   [1, 0],
                [0, 0.5], [0.6, 0.4], [1, 0.5],
                [0, 1],   [0.5, 1],   [1, 1]
            ],
            colors: [
                color.color.opacity(0.45), color.color.opacity(0.30), color.color.opacity(0.40),
                color.color.opacity(0.15), color.color.opacity(0.10), color.color.opacity(0.20),
                .clear,              .clear,              .clear
            ]
        )
    }
}

