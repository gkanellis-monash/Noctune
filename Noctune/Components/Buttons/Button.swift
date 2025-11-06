//
//  PrimaryButton.swift
//  Noctune
//
//  Created by Georgia Kanellis on 17/9/2025.
//

import SwiftUI

struct PrimaryButton: View {
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .fontWeight(.semibold)
                .foregroundColor(.noctuneOnAccent)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.noctuneAccent)
                .cornerRadius(30)
        }
    }
}


struct SecondaryButton: View {
    let title: String
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(title)
                .fontWeight(.semibold)
                .foregroundColor(.noctuneOnAccent)
                .frame(maxWidth: .infinity)
                .padding()
                .background(Color.noctuneAccent.opacity(0.2))
                .cornerRadius(30)
        }
    }
}


struct CircularActionButton: View {
    let iconName: String
    let size: CGFloat
    let action: () -> Void
    
    init(iconName: String, size: CGFloat = 80, action: @escaping () -> Void) {
        self.iconName = iconName
        self.size = size
        self.action = action
    }
    
    var body: some View {
        Button(action: action) {
            Image(systemName: iconName)
                .font(.system(size: size * 0.4))
                .foregroundColor(.noctuneOnAccent)
                .frame(width: size, height: size)
                .background(Color.noctuneAccent)
                .clipShape(Circle())
        }
    }
}


