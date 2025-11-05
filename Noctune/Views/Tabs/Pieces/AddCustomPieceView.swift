//
//  AddCustomPieceView.swift
//  Noctune
//
//  Created by Georgia Kanellis on 18/9/2025.
//

import SwiftUI

struct AddCustomPieceView: View {
    var namespace: Namespace.ID
    let instrument: Instrument
    
    @Environment(\.dismiss) var dismiss
    @StateObject private var pieceDataManager = MusicPieceDataManager.shared
    
    // MARK: - State Variables
    @State private var pieceTitle = ""
    @State private var composer = ""
    @State private var showingEmptyFieldAlert = false
    @State private var showingDuplicateAlert = false
    @State private var showingSuccessMessage = false
    
    var body: some View {
        ZStack {
            WaveBackground()
            
            VStack(spacing: 24) {
                // MARK: - Form Section
                VStack(spacing: 20) {
                    // Piece Title Field
                    CustomTextField(
                        title: "Piece Title:",
                        placeholder: "Add Piece Name...",
                        text: $pieceTitle
                    )
                    
                    // Composer Field
                    CustomTextField(
                        title: "Composer:",
                        placeholder: "Add Composer Name...",
                        text: $composer
                    )
                }
                .padding(.horizontal, 24)
                .padding(.top, 40)
                
                Spacer()
                
                // MARK: - Save Button
                Button(action: savePiece) {
                    Text("Add to My Pieces")
                        .fontWeight(.bold)
                        .foregroundColor(.noctuneOnAccent)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(
                            // Disable button if fields are empty
                            (pieceTitle.isEmpty || composer.isEmpty)
                            ? Color.noctuneAccent.opacity(0.5)
                            : Color.noctuneAccent
                        )
                        .cornerRadius(25)
                        .shadow(
                            color: Color.black.opacity(0.2),
                            radius: 8,
                            x: 0,
                            y: 4
                        )
                }
                .disabled(pieceTitle.isEmpty || composer.isEmpty)
                .padding(.horizontal, 24)
                .padding(.bottom, 34)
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
        .navigationTitle("Add Custom Piece")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .tabBar)
        .alert("Empty Fields", isPresented: $showingEmptyFieldAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("Please enter both piece title and composer name.")
        }
        .alert("Already in Library", isPresented: $showingDuplicateAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text("'\(pieceTitle)' by \(composer) is already in your \(instrument.name) pieces.")
        }
    }
    
    // MARK: - Actions
    
    /// Save the custom piece to the library
    private func savePiece() {
        // Trim whitespace
        let trimmedTitle = pieceTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedComposer = composer.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Validate fields are not empty
        guard !trimmedTitle.isEmpty && !trimmedComposer.isEmpty else {
            showingEmptyFieldAlert = true
            return
        }
        
        // Create new piece
        let newPiece = MusicPiece(
            title: trimmedTitle,
            composer: trimmedComposer,
            instrumentId: instrument.id,
            isCustom: true  // Mark as custom piece
        )
        
        // Try to add piece
        let success = pieceDataManager.addPiece(newPiece)
        
        if success {
            // Show success message
            showingSuccessMessage = true
            
            // Clear fields
            pieceTitle = ""
            composer = ""
            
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

struct AddCustomPieceView_Previews: PreviewProvider {
    @Namespace static var previewNamespace
    
    static var previews: some View {
        NavigationView {
            AddCustomPieceView(
                namespace: previewNamespace,
                instrument: Instrument(name: "Piano", iconName: "pianokeys")
            )
        }
    }
}
