//
//  PieceHeaderSection.swift
//  Noctune
//
//  Created by Georgia Kanellis on 7/11/2025.
//


import SwiftUI

struct PieceHeaderSection: View {
    let piece: MusicPiece
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Composer
            HStack {
                Image(systemName: "person.fill")
                    .foregroundColor(.noctuneAccent)
                Text(piece.composer)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(.noctuneOnSurface)
            }
            
            // Piece type indicator
            HStack {
                Image(systemName: "music.note")
                    .foregroundColor(.noctuneAccent)
                Text(piece.isCustom ? " Custom Piece" : " From Library")
                    .font(.subheadline)
                    .foregroundColor(.noctuneOnSurface.opacity(0.7))
            }
            
            // Date added
            HStack {
                Image(systemName: "calendar")
                    .foregroundColor(.noctuneAccent)
                Text("Added \(piece.dateCreated.formatted(date: .abbreviated, time: .omitted))")
                    .font(.subheadline)
                    .foregroundColor(.noctuneOnSurface.opacity(0.7))
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
}
