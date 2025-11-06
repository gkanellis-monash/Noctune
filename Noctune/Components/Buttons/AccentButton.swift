//
//  AccentButton.swift
//  Noctune
//
//  Created by Georgia Kanellis on 7/11/2025.
//

import SwiftUI

struct AccentButton: View {
    let title: String
    let icon: String?
    let action: () -> Void
    let isDisabled: Bool
    
    init(
        title: String,
        icon: String? = nil,
        isDisabled: Bool = false,
        action: @escaping () -> Void
    ) {
        self.title = title
        self.icon = icon
        self.isDisabled = isDisabled
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            HStack {
                if let icon = icon {
                    Image(systemName: icon)
                        .font(.title3)
                }
                Text(title)
                    .fontWeight(.bold)
            }
            .foregroundColor(.noctuneOnAccent)
            .frame(maxWidth: .infinity)
            .padding()
            .background(buttonBackground)
            .cornerRadius(25)
            .shadow(
                color: Color.black.opacity(isDisabled ? 0 : 0.2),
                radius: 8,
                x: 0,
                y: 4
            )
        }
        .disabled(isDisabled)
        .opacity(isDisabled ? 0.5 : 1.0)
    }
    
    private var buttonBackground: Color {
        isDisabled ? Color.noctuneAccent.opacity(0.5) : Color.noctuneAccent
    }
}

// MARK: - Preview

struct AccentButton_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 20) {
            AccentButton(
                title: "Save",
                icon: "checkmark.circle.fill",
                action: {}
            )
            
            AccentButton(
                title: "Disabled",
                icon: "xmark",
                isDisabled: true,
                action: {}
            )
        }
        .padding()
        .background(Color.noctunePrimaryBackground)
    }
}
