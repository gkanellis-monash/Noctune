//
//  CustomTextField.swift
//  Noctune
//
//  Created by Georgia Kanellis on 18/9/2025.
//

import SwiftUI

struct CustomTextField: View {
    let title: String?
    let placeholder: String
    @Binding var text: String
    let keyboardType: UIKeyboardType
    let onCommit: (() -> Void)?
    
    // Default initializer with most common settings
    init(
        title: String? = nil,
        placeholder: String,
        text: Binding<String>,
        keyboardType: UIKeyboardType = .default,
        onCommit: (() -> Void)? = nil
    ) {
        self.title = title
        self.placeholder = placeholder
        self._text = text
        self.keyboardType = keyboardType
        self.onCommit = onCommit
    }
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Optional title label
            if let title = title {
                Text(title)
                    .foregroundColor(.noctuneOnSurface)
                    .font(.body)
            }
            
            // Text field with consistent styling
            TextField(placeholder, text: $text)
                .padding()
                .background(Color.noctuneSurface)
                .cornerRadius(20)
                .foregroundColor(.noctuneOnSurface)
                .keyboardType(keyboardType)
                .onSubmit {
                    onCommit?()
                }
        }
    }
}

// MARK: - Preview

struct CustomTextField_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 20) {
            // Basic text field
            CustomTextField(
                placeholder: "Enter text...",
                text: .constant("")
            )
            
            // Text field with title
            CustomTextField(
                title: "Name:",
                placeholder: "Add Instrument Name...",
                text: .constant("")
            )
            
            // Number input with callback
            CustomTextField(
                title: "BPM:",
                placeholder: "120",
                text: .constant(""),
                keyboardType: .numberPad,
                onCommit: {
                    print("User finished typing")
                }
            )
        }
        .padding()
        .background(Color.noctunePrimaryBackground)
    }
}
