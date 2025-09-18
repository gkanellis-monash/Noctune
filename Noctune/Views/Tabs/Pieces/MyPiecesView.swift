//
//  MyPiecesView.swift
//  Noctune
//
//  Created by Georgia Kanellis on 17/9/2025.
//

import SwiftUI

//
//  MyPiecesView.swift
//  Noctune
//
//  Created by Georgia Kanellis on 30/8/2025.
//

import SwiftUI

struct MyPiecesView: View {
    var namespace: Namespace.ID
    @State private var showingAddPiece = false
    
    // Sample pieces for now - will connect to Firebase later
    let samplePieces = [
        "Clair de Lune",
        "Nocturne Op 9 No 2",
        "Für Elise",
        "Moonlight Sonata",
        "custom",
        "custom",
        "custom",
        "custom",
        "custom",
        "custom",
        "custom"
    ]
    
    var body: some View {
        NavigationView {
            ZStack {
                WaveBackground()
                
                ScrollView {
                    VStack(spacing: 16) {
                        // Show pieces if any exist
                        if samplePieces.isEmpty {
                            // Empty state
                            VStack(spacing: 20) {
                                Image(systemName: "music.note")
                                    .font(.system(size: 50))
                                    .foregroundColor(.noctuneOnSurface.opacity(0.5))
                                
                                Text("No pieces yet")
                                    .font(.title2)
                                    .fontWeight(.medium)
                                    .foregroundColor(.noctuneOnSurface)
                                
                                Text("Add your first piece to start practicing")
                                    .font(.body)
                                    .foregroundColor(.noctuneOnSurface.opacity(0.7))
                                    .multilineTextAlignment(.center)
                            }
                            .padding(.top, 100)
                        } else {
                            // Show pieces
                            ForEach(samplePieces, id: \.self) { piece in
                                PieceRow(title: piece)
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("My Pieces")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        showingAddPiece = true
                    }) {
                        Image(systemName: "plus")
                            .foregroundColor(.noctuneOnInfo)
                    }
                }
            }
        }
        .sheet(isPresented: $showingAddPiece) {
            Text("Add Piece View - Coming Soon")
                .padding()
        }
    }
}

// Simple piece row component
struct PieceRow: View {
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

struct MyPiecesView_Previews: PreviewProvider {
    @Namespace static var previewNamespace
    
    static var previews: some View {
        MyPiecesView(namespace: previewNamespace)
    }
}
