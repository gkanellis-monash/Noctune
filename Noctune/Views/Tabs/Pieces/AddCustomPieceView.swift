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
    @State private var notes: String = ""
    @State private var showingEmptyFieldAlert = false
    @State private var showingDuplicateAlert = false
    @State private var showingSuccessMessage = false
    
    var body: some View {
        ZStack {
            WaveBackgroundStatic()
            
            VStack(spacing: 24) {
                // MARK: - Form Section
                AddPieceForm(
                    title: $pieceTitle,
                    composer: $composer
                )
                .padding(.horizontal, 24)
                .padding(.top, 40)

                // Notes Section
                VStack(alignment: .leading, spacing: 8) {
                    Text("Notes (Optional)")
                        .font(.subheadline)
                        .foregroundColor(.noctuneOnSurface)
                        .padding(.leading, 4)
                    
                    ZStack(alignment: .topLeading) {
                        if notes.isEmpty {
                            Text("Add practice notes, performance tips, or any reminders...")
                                .foregroundColor(.noctuneOnSurface.opacity(0.4))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 12)
                        }
                        
                        TextEditor(text: $notes)
                            .scrollContentBackground(.hidden)
                            .frame(minHeight: 100)
                            .padding(4)
                            .background(Color.noctuneSurface)
                            .cornerRadius(12)
                            .foregroundColor(.noctuneOnPrimary)
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 8)

                Spacer()
                
                // MARK: - Save Button
                AccentButton(
                    title: "Add to My Pieces",
                    isDisabled: pieceTitle.isEmpty || composer.isEmpty,
                    action: savePiece
                )
                .padding(.horizontal, 24)
                .padding(.bottom, 34)
            }
        }
        .navigationTitle("Add Custom Piece")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar(.visible, for: .tabBar)
        .successToast(
            isPresented: $showingSuccessMessage,
            message: "Added to My Pieces!"
        )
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
    
    private func savePiece() {
        let trimmedTitle = pieceTitle.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedComposer = composer.trimmingCharacters(in: .whitespacesAndNewlines)
        let trimmedNotes = notes.trimmingCharacters(in: .whitespacesAndNewlines)
        
        guard !trimmedTitle.isEmpty && !trimmedComposer.isEmpty else {
            showingEmptyFieldAlert = true
            return
        }
        
        let newPiece = MusicPiece(
            title: trimmedTitle,
            composer: trimmedComposer,
            instrumentId: instrument.id,
            isCustom: true,
            notes: trimmedNotes.isEmpty ? nil : trimmedNotes
        )
        
        let success = pieceDataManager.addPiece(newPiece)
        
        if success {
            showingSuccessMessage = true
            pieceTitle = ""
            composer = ""
            notes = ""
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                dismiss()
            }
        } else {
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
