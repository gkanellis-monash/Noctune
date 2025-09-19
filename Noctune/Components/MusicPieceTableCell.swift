//
//  MusicPieceTableCell.swift
//  Noctune
//
//  Created by Georgia Kanellis on 18/9/2025.
//

import SwiftUI

// Simple piece row component
struct MusicPieceTableCell: View {
    let title: String
    
    var body: some View {
        HStack {
            Text(title)
                .font(.body)
                .fontWeight(.medium)
                .foregroundColor(.noctuneOnSurface)
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .foregroundColor(.noctuneOnSurface.opacity(0.4))
                .font(.caption)
        }
        .padding(24)
        .background(Color.noctuneSurface.opacity(0.9))
        .cornerRadius(25)
    }
}


struct APIPieceTableCell: View {
    let piece: APIPiece
    let onAdd: () -> Void
    
    var body: some View {
        HStack {
            VStack(alignment: .leading, spacing: 4) {
                Text(piece.title)
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundColor(.noctuneOnSurface)
                
                Text(piece.composer)
                    .font(.caption)
                    .foregroundColor(.noctuneOnSurface.opacity(0.4))
            }
            
            Spacer()
            
            Button(action: onAdd) {
                Image(systemName: "chevron.right")
                    .foregroundColor(.noctuneOnSurface.opacity(0.9))
                    .font(.caption)
            }
        }
        .padding()
        .background(Color.noctuneSurface.opacity(0.9))
        .cornerRadius(25)
    }
}
