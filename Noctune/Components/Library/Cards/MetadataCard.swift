//
//  MetadataRow.swift
//  Noctune
//
//  Created by Georgia Kanellis on 2/11/2025.
//  A reusable component for displaying metadata key-value pairs
//

import SwiftUI

struct MetadataCard: View {
    let icon: String
    let label: String
    let value: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack(spacing: 6) {
                Image(systemName: icon)
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.noctuneOnLanding)
                
                Text(label)
                    .font(.caption)
                    .fontWeight(.bold)
                    .foregroundColor(.noctuneOnLanding)
            }
            
            Text(value)
                .font(.subheadline)
                .foregroundColor(.noctuneOnPrimary)
                .lineLimit(3)
        }
        .padding(8)
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            ZStack {
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(.ultraThinMaterial)
                RoundedRectangle(cornerRadius: 16, style: .continuous)
                    .fill(Color.noctuneSurface.opacity(0.9))
            }
        )
    }
}
