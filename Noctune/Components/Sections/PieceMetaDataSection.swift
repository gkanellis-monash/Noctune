//
//  PieceMetaDataSection.swift
//  Noctune
//
//  Created by Georgia Kanellis on 7/11/2025.
//

import SwiftUI

struct PieceMetadataSection: View {
    let piece: MusicPiece
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Piece Information")
                .font(.headline)
                .foregroundColor(.noctuneOnSurface)
                .padding(.horizontal)
            
            VStack(spacing: 12) {
                if let keySignature = piece.keySignature {
                    MetadataRow(
                        icon: "key.fill",
                        label: "Key Signature",
                        value: keySignature
                    )
                }
                
                if let timeSignature = piece.timeSignature {
                    MetadataRow(
                        icon: "metronome.fill",
                        label: "Time Signature",
                        value: timeSignature
                    )
                }
                
                if let difficulty = piece.difficulty {
                    MetadataRow(
                        icon: "chart.bar.fill",
                        label: "Difficulty",
                        value: difficulty
                    )
                }
            }
        }
        .padding(.vertical, 8)
    }
}
