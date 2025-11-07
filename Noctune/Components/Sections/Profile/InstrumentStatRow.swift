//
//  InstrumentStatRow.swift
//  Noctune
//
//  Created by Georgia Kanellis on 7/11/2025.
//

import SwiftUI

struct InstrumentStatRow: View {
    let stat: InstrumentStat
    
    var body: some View {
        HStack(spacing: 12) {
            // Icon
            ZStack {
                Circle()
                    .fill(Color.noctuneOnLanding.opacity(0.2))
                    .frame(width: 44, height: 44)
                
                Image(stat.icon)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .frame(width: 24, height: 24)
                    .foregroundColor(.noctuneOnLanding)
            }
            
            // Name and pieces
            VStack(alignment: .leading, spacing: 4) {
                Text(stat.name)
                    .font(.subheadline)
                    .fontWeight(.medium)
                    .foregroundColor(.noctuneOnPrimary)
                
                Text("\(stat.pieceCount) piece\(stat.pieceCount == 1 ? "" : "s")")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
            
            Spacer()
            
            // Time
            VStack(alignment: .trailing, spacing: 4) {
                Text(formatDuration(stat.totalTime))
                    .font(.subheadline)
                    .fontWeight(.semibold)
                    .foregroundColor(.noctuneOnPrimary)
                
                Text("practiced")
                    .font(.caption)
                    .foregroundColor(.secondary)
            }
        }
        .padding(.vertical, 8)
    }
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let hours = Int(duration) / 3600
        let minutes = (Int(duration) % 3600) / 60
        
        if hours > 0 {
            return "\(hours)h \(minutes)m"
        } else {
            return "\(minutes)m"
        }
    }
}
