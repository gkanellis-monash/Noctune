//
//  AddSpecificPieceView.swift
//  Noctune
//
//  Created by Georgia Kanellis on 18/9/2025.
//

import SwiftUI

struct AddSpecificPieceView: View {
    let piece: APIPiece
    let instrument: Instrument
    var namespace: Namespace.ID
    
    @Environment(\.dismiss) var dismiss
    @StateObject private var pieceDataManager = MusicPieceDataManager.shared
    
    @State private var showingDuplicateAlert = false
    @State private var showingSuccessMessage = false
    
    var body: some View {
        ZStack {
            WaveBackgroundStatic()
            
            ScrollView {
                VStack(alignment: .leading, spacing: 24) {
                    // MARK: - Piece Title
                    VStack(alignment: .leading, spacing: 8) {
                        Text(piece.title)
                            .font(.title2)
                            .fontWeight(.bold)
                            .foregroundColor(.noctuneOnSurface)
                        
                        if let subtitle = piece.subtitle, !subtitle.isEmpty {
                            Text(subtitle)
                                .font(.subheadline)
                                .foregroundColor(.noctuneOnSurface.opacity(0.8))
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top)
                    
                    Divider()
                        .padding(.horizontal)
                    
                    // MARK: - Metadata Section
                    PieceMetadataDisplay(piece: piece)
                    
                    Divider()
                        .padding(.horizontal)
                    
                    // MARK: - Additional Info
                    VStack(alignment: .leading, spacing: 12) {
                        Text("About This Piece")
                            .font(.headline)
                            .foregroundColor(.noctuneOnSurface)
                        
                        Text("Additional details about key, tempo, and style may be added in future versions.")
                            .font(.caption)
                            .foregroundColor(.noctuneOnSurface.opacity(0.6))
                            .italic()
                    }
                    .padding(.horizontal)
                    
                    Spacer(minLength: 100)
                }
            }
            
            // MARK: - Add Button
            VStack {
                Spacer()
                
                AccentButton(
                    title: "Add to My Pieces!",
                    action: addPieceToLibrary
                )
                .padding(.horizontal, 24)
                .padding(.bottom, 34)
            }
        }
        .navigationTitle("Add \(piece.title)")
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
        .toolbar(.visible, for: .tabBar)
        .successToast(
            isPresented: $showingSuccessMessage,
            message: "Added to My Pieces!"
        )
        .alert("Already in Library", isPresented: $showingDuplicateAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("'\(piece.title)' is already in your \(instrument.name) pieces.")
        }
    }
    
    // MARK: - Actions
    
    private func addPieceToLibrary() {
        let success = pieceDataManager.addAPIPiece(piece, to: instrument.id)
        
        if success {
            showingSuccessMessage = true
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                dismiss()
            }
        } else {
            showingDuplicateAlert = true
        }
    }
}

// MARK: - Preview

struct AddSpecificPieceView_Previews: PreviewProvider {
    @Namespace static var previewNamespace
    
    static var previews: some View {
        AddSpecificPieceView(
            piece: APIPiece(
                id: "1",
                title: "Moonlight Sonata",
                subtitle: "Piano Sonata No. 14 in C-sharp minor",
                genre: "Keyboard",
                popular: "1",
                recommended: "1",
                composerName: "Ludwig van Beethoven"
            ),
            instrument: Instrument(name: "Piano", iconName: "pianokeys"),
            namespace: previewNamespace
        )
    }
}
