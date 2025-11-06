//
//  PieceNotesSection.swift
//  Noctune
//
//  Created by Georgia Kanellis on 7/11/2025.
//

import SwiftUI

struct PieceNotesSection: View {
    let notes: String
    
    var body: some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Notes")
                .font(.headline)
                .foregroundColor(.noctuneOnSurface)
            
            Text(notes)
                .font(.body)
                .foregroundColor(.noctuneOnSurface.opacity(0.8))
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.noctuneSurface.opacity(0.5))
                .cornerRadius(12)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
}
