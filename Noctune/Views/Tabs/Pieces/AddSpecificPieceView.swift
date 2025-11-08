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
    @State private var showingErrorAlert = false
    @State private var errorMessage = ""
    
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
                    VStack(alignment: .leading, spacing: 16) {
                        Text("Details")
                            .font(.headline)
                            .foregroundColor(.noctuneOnSurface)
                        
                        PieceMetadataDisplay(apiPiece: piece)
                    }
                    .padding(.horizontal)
                    

                    
                    // MARK: - Debug Info (show if missing data)
                    if piece.composerPeriod == nil &&
                        piece.composerBirth == nil &&
                        piece.compositionYear == nil {
                        VStack(alignment: .leading, spacing: 8) {
                            HStack {
                                Image(systemName: "info.circle")
                                    .foregroundColor(.noctuneOnSurface.opacity(0.5))
                                Text("Limited metadata available for this piece")
                                    .font(.caption)
                                    .foregroundColor(.noctuneOnSurface.opacity(0.6))
                            }
                        }
                        .padding()
                        .background(
                            RoundedRectangle(cornerRadius: 12)
                                .fill(Color.noctuneOnSurface.opacity(0.05))
                        )
                        .padding(.horizontal)
                    }
                    
                    Spacer(minLength: 120)
                }
                .frame(maxWidth: .infinity, alignment: .leading)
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
            // MARK: - Bottom Spacer for Floating Button
            Section {
                Color.clear.frame(height: 100)
            }
            .listRowBackground(Color.clear)
            .listRowSeparator(.hidden)
            .listRowInsets(EdgeInsets())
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
        .alert("Error Adding Piece", isPresented: $showingErrorAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }
    
    // MARK: - Actions
    private func addPieceToLibrary() {
        print("🎵 Attempting to add piece: \(piece.title)")
        print("   Composer: \(piece.composerName)")
        print("   Instrument ID: \(instrument.id)")
        
        Task { @MainActor in
            do {
                let success = try await pieceDataManager.addAPIPiece(piece, to: instrument.id)
                
                if success {
                    print("✅ Successfully added piece")
                    showingSuccessMessage = true
                    
                    DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                        dismiss()
                    }
                } else {
                    print("⚠️ Piece already exists")
                    showingDuplicateAlert = true
                }
            } catch {
                print("❌ Error adding piece: \(error)")
                errorMessage = "Failed to add piece: \(error.localizedDescription)"
                showingErrorAlert = true
            }
        }
    }
}
