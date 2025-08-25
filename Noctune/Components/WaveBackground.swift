//
//  WaveBackground.swift
//  Noctune
//
//  Created by Georgia Kanellis on 25/8/2025.
//

import SwiftUI

struct WaveBackground: View {
    // MARK: - Layout Constants
    private let topStartY: CGFloat = 0.55
    private let topEndY: CGFloat = 0.75
    private let topControl1 = CGPoint(x: 0.45, y: 0.45)
    private let topControl2 = CGPoint(x: 0.7, y: 0.75)

    private let bottomStartY: CGFloat = 0.75
    private let bottomEndY: CGFloat = 0.85
    private let bottomControl1 = CGPoint(x: 0.2, y: 0.9)
    private let bottomControl2 = CGPoint(x: 0.6, y: 0.7)

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.noctunePrimaryBackground
                .ignoresSafeArea()

            // Tertiary wave — sits furthest back
            WaveShape(
                startY: topStartY,
                endY: topEndY,
                control1: topControl1,
                control2: topControl2
            )
            .fill(Color.noctuneTertiaryBackground)
            .frame(maxHeight: .infinity, alignment: .bottom)
            .padding(.bottom, -100)

            // Secondary wave — now in front + raised slightly
            WaveShape(
                startY: bottomStartY,
                endY: bottomEndY,
                control1: bottomControl1,
                control2: bottomControl2
            )
            .fill(Color.noctuneSecondaryBackground)
            .frame(maxHeight: .infinity, alignment: .bottom)
            .padding(.bottom, -100)
        }
    }
}




struct SplashBackground: View {
    // MARK: - Layout Constants
    private let topStartY: CGFloat = 0.55
    private let topEndY: CGFloat = 0.75
    private let topControl1 = CGPoint(x: 0.45, y: 0.45)
    private let topControl2 = CGPoint(x: 0.7, y: 0.75)

    private let bottomStartY: CGFloat = 0.75
    private let bottomEndY: CGFloat = 0.85
    private let bottomControl1 = CGPoint(x: 0.2, y: 0.9)
    private let bottomControl2 = CGPoint(x: 0.6, y: 0.7)

    var body: some View {
        ZStack(alignment: .bottom) {
            Color.noctunePrimaryBackground
                .ignoresSafeArea()

            // Tertiary wave — sits furthest back
            WaveShape(
                startY: topStartY,
                endY: topEndY,
                control1: topControl1,
                control2: topControl2
            )
            .fill(Color.noctuneTertiaryBackground)
            .frame(maxHeight: .infinity, alignment: .bottom)
            .padding(.bottom, -100)

            // Secondary wave — now in front + raised slightly
            WaveShape(
                startY: bottomStartY,
                endY: bottomEndY,
                control1: bottomControl1,
                control2: bottomControl2
            )
            .fill(Color.noctuneSecondaryBackground)
            .frame(maxHeight: .infinity, alignment: .bottom)
            .padding(.bottom, -100)
        }
    }
}
