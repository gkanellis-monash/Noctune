//
//  SegmentControl.swift
//  Noctune
//
//  Created by Georgia Kanellis on 1/11/2025.
//

import SwiftUI

struct SegmentedControl<T: Hashable & RawRepresentable>: View where T.RawValue == String {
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
                    Text(option.rawValue)
                        .font(.subheadline)
                        .fontWeight(.semibold)
                        .foregroundColor(selection == option ? .noctuneOnAccent : .noctuneOnSurface.opacity(0.9))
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
}

// MARK: - Preview

struct SegmentedControlView_Previews: PreviewProvider {
    enum TestOption: String, CaseIterable {
        case first = "First"
        case second = "Second"
        case third = "Third"
    }
    
    struct PreviewWrapper: View {
        @State private var selection: TestOption = .first
        
        var body: some View {
            VStack(spacing: 20) {
                SegmentedControl(options: TestOption.allCases, selection: $selection)
                    .padding()
                
                Text("Selected: \(selection.rawValue)")
                    .foregroundColor(.noctuneOnSurface)
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.noctunePrimaryBackground)
        }
    }
    
    static var previews: some View {
        PreviewWrapper()
    }
}
