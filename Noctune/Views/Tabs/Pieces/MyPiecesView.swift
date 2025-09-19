//
//  MyPiecesView.swift
//  Noctune
//
//  Created by Georgia Kanellis on 17/9/2025.
//

import SwiftUI

// MARK: - View
struct MyPiecesView: View {
    var namespace: Namespace.ID
    @State private var showingAddPiece = false
    @StateObject private var pieceDataManager = MusicPieceDataManager.shared
    let instrument: Instrument
    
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
    
    
    private var instrumentPieces: [MusicPiece] {
        pieceDataManager.pieces.filter { $0.instrumentId == instrument.id }
    }
    
    
    var body: some View {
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
                            ForEach(instrumentPieces) { piece in
                                MusicPieceTableCell(title: piece.title)
                            }
                        }
                    }
                    .padding()
                }
            }
            .navigationTitle("My \(instrument.name) Pieces")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    NavigationLink(destination: AllPiecesView(instrument: instrument, namespace: namespace)) {
                        Image(systemName: "plus")
                            .foregroundColor(.noctuneOnInfo)
                    }
                }
            }
    }
}

struct MyPiecesView_Previews: PreviewProvider {
    @Namespace static var previewNamespace
    
    static var previews: some View {
        MyPiecesView(namespace: previewNamespace, instrument: Instrument(name: "Piano", iconName: "pianokeys"))
    }
}
