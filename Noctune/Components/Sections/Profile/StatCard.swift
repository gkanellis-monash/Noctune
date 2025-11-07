//
//  StatCard.swift
//  Noctune
//
//  Created by Georgia Kanellis on 7/11/2025.
//

import SwiftUI

struct StatCard: View {
    let title: String
    let value: String
    let icon: String
    let color: Color
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: icon)
                    .foregroundColor(color)
                    .font(.system(size: 20))
                Spacer()
            }
            
            Spacer()
            
            Text(value)
                .font(.system(size: 28, weight: .bold, design: .rounded))
                .foregroundColor(.noctuneOnPrimary)
            
            Text(title)
                .font(.subheadline)
                .foregroundColor(.secondary)
        }
        .padding()
        .frame(maxWidth: .infinity, alignment: .leading)
        .background(
            ZStack {
               RoundedRectangle(cornerRadius: 24, style: .continuous)
                   .fill(.ultraThinMaterial)
               RoundedRectangle(cornerRadius: 24, style: .continuous)
                   .fill(Color.noctuneSurface.opacity(0.9))
           }
        )
        .cornerRadius(16)
        .shadow(color: Color.noctuneOnLanding.opacity(0.1), radius: 8, x: 0, y: 4)
    }
}
