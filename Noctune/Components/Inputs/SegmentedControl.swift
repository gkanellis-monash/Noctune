//
//  SegmentedControl.swift
//  Noctune
//
//  Created by Georgia Kanellis on 1/11/2025.
//

import SwiftUI

struct SegmentedControl<T: SegmentDisplayable>: View {
    let options: [T]
    @Binding var selection: T
    
    @Namespace private var animation
    
    var body: some View {
        HStack(spacing: 0) {
            ForEach(options, id: \.self) { option in
                Button(action: {
                    withAnimation(.spring(response: 0.3, dampingFraction: 0.7)) {
                        selection = option
                    }
                }) {
                    // Apply color styling (uniform for all types)
                    option.displayContent
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(iconColor(isSelected: selection == option))
                        .opacity(iconOpacity(isSelected: selection == option))
                        .frame(maxWidth: .infinity)
                        .padding(.vertical, 12)
                        .shadow(color: Color.noctuneOnLanding.opacity(0.3), radius: 8, x: 0, y: 4)
                        .background(
                            ZStack {
                                if selection == option {
                                    RoundedRectangle(cornerRadius: 24)
                                        .fill(Color.noctuneAccent)
                                        .matchedGeometryEffect(id: "segment", in: animation)
                                }
                            }
                        )
                        .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
            }
        }
        .background(
            RoundedRectangle(cornerRadius: 24)
                .fill(Color.noctuneSurface.opacity(0.5))
        )
        .padding(4)
    }
    
    // Centralized color logic (same for ALL segment types)
    private func iconColor(isSelected: Bool) -> Color {
        if isSelected {
            return .noctuneOnAccent  // Light on accent background
        } else {
            return .noctuneOnSurface  // Normal color when not selected
        }
    }
    
    private func iconOpacity(isSelected: Bool) -> Double {
        isSelected ? 1.0 : 0.6  // Dimmer when not selected
    }
}
