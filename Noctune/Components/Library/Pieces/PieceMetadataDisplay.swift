//
//  PieceMetadataDisplay.swift
//  Noctune
//
//  Created by Georgia Kanellis on 7/11/2025.
//

import SwiftUI

struct PieceMetadataDisplay: View {
    let piece: APIPiece
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // Composer
            MetadataRow(
                label: "Composer",
                value: piece.composerName
            )
            
            // Genre
            if let genre = piece.genre {
                MetadataRow(
                    label: "Genre",
                    value: genre
                )
            }
            
            // Popular badge
            if piece.popular == "1" {
                HStack {
                    Image(systemName: "star.fill")
                        .foregroundColor(.noctuneAccent)
                    Text("Popular Piece")
                        .font(.subheadline)
                        .foregroundColor(.noctuneOnSurface)
                }
                .padding(.horizontal)
            }
            
            // Recommended badge
            if piece.recommended == "1" {
                HStack {
                    Image(systemName: "checkmark.seal.fill")
                        .foregroundColor(.noctuneAccent)
                    Text("Recommended")
                        .font(.subheadline)
                        .foregroundColor(.noctuneOnSurface)
                }
                .padding(.horizontal)
            }
        }
    }
}
