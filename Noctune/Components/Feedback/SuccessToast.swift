//
//  SuccessToast.swift
//  Noctune
//
//  Created by Georgia Kanellis on 7/11/2025.
//

import SwiftUI

struct SuccessToast: View {
    let message: String
    let icon: String
    
    init(message: String, icon: String = "checkmark.circle.fill") {
        self.message = message
        self.icon = icon
    }
    
    var body: some View {
        VStack {
            Spacer()
            
            HStack {
                Image(systemName: icon)
                    .foregroundColor(.noctuneSuccess)
                Text(message)
                    .foregroundColor(.noctuneOnSurface)
                    .fontWeight(.semibold)
            }
            .padding()
            .background(Color.noctuneSurface)
            .cornerRadius(24)
            .shadow(radius: 10)
            .padding(.bottom, 120)
        }
        .transition(.move(edge: .bottom).combined(with: .opacity))
    }
}

// MARK: - View Extension for Easy Usage

extension View {
    /// Shows a success toast overlay
    /// - Parameters:
    ///   - isPresented: Binding to control visibility
    ///   - message: The success message to display
    ///   - icon: SF Symbol name (default: checkmark.circle.fill)
    func successToast(
        isPresented: Binding<Bool>,
        message: String,
        icon: String = "checkmark.circle.fill"
    ) -> some View {
        ZStack {
            self
            
            if isPresented.wrappedValue {
                SuccessToast(message: message, icon: icon)
                    .animation(.spring(), value: isPresented.wrappedValue)
            }
        }
    }
}
