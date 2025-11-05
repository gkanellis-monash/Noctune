//
//  MetaDataRow.swift
//  Noctune
//
//  Created by Georgia Kanellis on 2/11/2025.
//
//  A reusable component for displaying metadata key-value pairs
//

import SwiftUI

struct MetadataRow: View {
    let label: String
    let value: String
    let icon: String?  // Optional icon
    
    // MARK: - Initializers
    
    /// Creates a metadata row with an icon
    init(icon: String, label: String, value: String) {
        self.icon = icon
        self.label = label
        self.value = value
    }
    
    /// Creates a metadata row without an icon
    init(label: String, value: String) {
        self.icon = nil
        self.label = label
        self.value = value
    }
    
    // MARK: - Body
    
    var body: some View {
        HStack(spacing: 12) {
            // Icon (if provided)
            if let icon = icon {
                Image(systemName: icon)
                    .font(.body)
                    .foregroundColor(.noctuneAccent)
                    .frame(width: 24)
            }
            
            // Label
            Text(label + ":")
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(.noctuneOnSurface.opacity(0.7))
                .frame(width: icon != nil ? 120 : 100, alignment: .leading)
            
            // Value
            Text(value)
                .font(.subheadline)
                .fontWeight(icon != nil ? .medium : .regular)
                .foregroundColor(.noctuneOnSurface)
            
            Spacer()
        }
        .padding(.horizontal)
    }
}

// MARK: - Preview

struct MetadataRow_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 16) {
            // With icon
            MetadataRow(
                icon: "key.fill",
                label: "Key Signature",
                value: "C# minor"
            )
            
            // Without icon
            MetadataRow(
                label: "Composer",
                value: "Ludwig van Beethoven"
            )
        }
        .padding()
        .background(Color.noctunePrimaryBackground)
        .previewLayout(.sizeThatFits)
    }
}
