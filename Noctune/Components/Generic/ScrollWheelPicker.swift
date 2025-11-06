//
//  ScrollWheelPicker.swift
//  Noctune
//
//  Created by Georgia Kanellis on 6/11/2025.
//

import SwiftUI

struct ScrollWheelPicker: View {
    let items: [Int]
    @Binding var selection: Int
    
    var body: some View {
        Picker("", selection: $selection) {
            ForEach(items, id: \.self) { item in
                Text("\(item)")
                    .font(.system(size: 24, weight: .light, design: .monospaced))
                    .foregroundColor(.noctuneOnSurface)
                    .tag(item)
            }
        }
        .pickerStyle(.wheel)
        .frame(width: 80, height: 150)
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(.ultraThinMaterial)
                .overlay(
                    RoundedRectangle(cornerRadius: 24)
                        .fill(Color.noctuneSurface.opacity(0.5))
                )
        )
    }
}
