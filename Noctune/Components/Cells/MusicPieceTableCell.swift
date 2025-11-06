//
//  MusicPieceTableCell.swift
//  Noctune
//
//  Created by Georgia Kanellis on 18/9/2025.
//

import SwiftUI

struct APIPieceTableCell: View {
    let piece: APIPiece
    let onAdd: () -> Void  // Callback when user taps "Add"
    
    var body: some View {
        HStack(spacing: 12) {
            // Left side: Music note icon
            Image(systemName: "music.note")
                .font(.title2)
                .foregroundColor(.noctuneAccent)
                .frame(width: 40, height: 40)
                .background(Color.noctuneAccent.opacity(0.1))
                .cornerRadius(8)
            
            // Middle: Piece information
            VStack(alignment: .leading, spacing: 4) {
                // Title (uses displayTitle computed property)
                Text(piece.displayTitle)
                    .font(.body)
                    .fontWeight(.semibold)
                    .foregroundColor(.noctuneOnSurface)
                    .lineLimit(2)
                
                // Composer name
                Text(piece.composerName)
                    .font(.subheadline)
                    .foregroundColor(.noctuneOnSurface.opacity(0.7))
                
                // Genre (if available)
                if let genre = piece.genre {
                    Text(genre)
                        .font(.caption)
                        .foregroundColor(.noctuneOnSurface.opacity(0.5))
                }
            }
            
            Spacer()
            
            // Right side: Add button
            Button(action: onAdd) {
                Image(systemName: "plus.circle.fill")
                    .font(.title2)
                    .foregroundColor(.noctuneAccent)
            }
            .buttonStyle(.plain)  // Prevents the whole row from being tappable
        }
        .padding()
        .background(Color.noctuneSurface)
        .cornerRadius(12)
        .shadow(color: Color.black.opacity(0.1), radius: 4, x: 0, y: 2)
    }
}


// MARK: - Preview
struct APIPieceTableCell_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 16) {
            APIPieceTableCell(
                piece: APIPiece(
                    id: "1",
                    title: "Moonlight Sonata",
                    subtitle: "Piano Sonata No. 14 in C-sharp minor",
                    genre: "Keyboard",
                    popular: "1",
                    recommended: "1"
                ),
                onAdd: {
                    print("Add tapped")
                }
            )
            
            APIPieceTableCell(
                piece: APIPiece(
                    id: "2",
                    title: "Symphony No. 5",
                    subtitle: "in C minor, Op. 67",
                    genre: "Orchestral",
                    popular: "1",
                    recommended: "1"
                ),
                onAdd: {
                    print("Add tapped")
                }
            )
        }
        .padding()
        .background(Color.noctunePrimaryBackground)
        .previewLayout(.sizeThatFits)
    }
}
