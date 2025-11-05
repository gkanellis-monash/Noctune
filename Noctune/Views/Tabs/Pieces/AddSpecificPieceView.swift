//
//  AddSpecificPieceView.swift
//  Noctune
//
//  Created by Georgia Kanellis on 18/9/2025.
//

//
//  AddSpecificPieceView.swift
//  Noctune
//
//  Created by Georgia Kanellis
//

import SwiftUI

struct AddSpecificPieceView: View {
    let piece: APIPiece
    let instrument: Instrument
    var namespace: Namespace.ID
    
    @Environment(\.dismiss) var dismiss
    @StateObject private var pieceDataManager = MusicPieceDataManager.shared
    
    // Alert states
    @State private var showingDuplicateAlert = false
    @State private var showingSuccessMessage = false
    
    var body: some View {
        ZStack {
            WaveBackground()
            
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
                    VStack(alignment: .leading, spacing: 16) {
                        MetadataRow(
                            label: "Composer",
                            value: piece.composerName
                        )
                        
                        if let genre = piece.genre {
                            MetadataRow(
                                label: "Genre",
                                value: genre
                            )
                        }
                        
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
                    
                    Divider()
                        .padding(.horizontal)
                    
                    // MARK: - Additional Info (Placeholder for future enhancement)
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
                    
                    Spacer(minLength: 100) // Space for button
                }
            }
            
            // MARK: - Add Button (Fixed at bottom)
            VStack {
                Spacer()
                
                Button(action: addPieceToLibrary) {
                    Text("Add to My Pieces!")
                        .fontWeight(.bold)
                        .foregroundColor(.noctuneOnAccent)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.noctuneAccent)
                        .cornerRadius(25)
                        .shadow(color: Color.black.opacity(0.2), radius: 8, x: 0, y: 4)
                }
                .padding(.horizontal, 24)
                .padding(.bottom, 34) // Safe area padding
            }
            
            // Success message overlay
            if showingSuccessMessage {
                VStack {
                    Spacer()
                    HStack {
                        Image(systemName: "checkmark.circle.fill")
                            .foregroundColor(.green)
                        Text("Added to My Pieces!")
                            .foregroundColor(.noctuneOnSurface)
                            .fontWeight(.semibold)
                    }
                    .padding()
                    .background(Color.noctuneSurface)
                    .cornerRadius(12)
                    .shadow(radius: 10)
                    .padding(.bottom, 120)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .animation(.spring(), value: showingSuccessMessage)
            }
        }
        .navigationTitle("Add \(piece.title)")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .tabBar)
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
            // Show success message briefly, then dismiss
            showingSuccessMessage = true
            
            // Dismiss after 1 second
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                dismiss()
            }
        } else {
            // Show duplicate alert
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
