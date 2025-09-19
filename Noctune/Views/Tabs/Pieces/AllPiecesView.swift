//
//  AllPiecesView.swift
//  Noctune
//
//  Created by Georgia Kanellis on 19/9/2025.
//

import SwiftUI

struct AllPiecesView: View {
    let instrument: Instrument
    var namespace: Namespace.ID
    @Environment(\.dismiss) var dismiss
    @State private var searchText = ""
    @StateObject private var pieceDataManager = MusicPieceDataManager.shared
    
    // Sample API pieces (will be replaced with actual API data)
    let apiPieces = [
        APIPiece(title: "Clair de Lune", composer: "Claude Debussy", detail: "Romantic"),
        APIPiece(title: "Nocturne Op.9 No.2", composer: "Frédéric Chopin", detail: "Romantic"),
        APIPiece(title: "Für Elise", composer: "Ludwig van Beethoven", detail: "Classical"),
        APIPiece(title: "Moonlight Sonata", composer: "Ludwig van Beethoven", detail: "Classical"),
        APIPiece(title: "The Well-Tempered Clavier", composer: "Johann Sebastian Bach", detail: "Baroque"),
    ]
    
    var filteredPieces: [APIPiece] {
        if searchText.isEmpty {
            return apiPieces
        } else {
            return apiPieces.filter { piece in
                piece.title.localizedCaseInsensitiveContains(searchText) ||
                piece.composer.localizedCaseInsensitiveContains(searchText)
            }
        }
    }
    
    var body: some View {
        NavigationView {
            ZStack {
                WaveBackground()
                
                VStack(spacing: 20) {
                    SearchBar(searchText: $searchText)
                        .padding(.horizontal)
                    
                    // Add Custom Piece Button
                    NavigationLink(destination: AddCustomPieceView(namespace: namespace, instrument: instrument)) {
                        Text("Add Custom Piece")
                            .fontWeight(.semibold)
                            .foregroundColor(.noctuneOnAccent)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.noctuneAccent)
                            .cornerRadius(25)
                    }
                    .padding(.horizontal)
                    
                    // API Pieces List
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(filteredPieces) { piece in
                                APIPieceTableCell(piece: piece, onAdd: {
                                    addAPIPiece(piece)
                                })
                            }
                        }
                        .padding()
                    }
                    
                    Spacer()
                }
            }
        }
    }
    
    
    // MARK: - Actions
    
    private func addAPIPiece(_ apiPiece: APIPiece) {
        pieceDataManager.addAPIPiece(apiPiece, to: instrument.id)
        dismiss()
    }
}


struct AllPiecesView_Previews: PreviewProvider {
    @Namespace static var previewNamespace
    
    static var previews: some View {
        AllPiecesView(
            instrument: Instrument(name: "Piano", iconName: "pianokeys"),
            namespace: previewNamespace
        )
    }
}
