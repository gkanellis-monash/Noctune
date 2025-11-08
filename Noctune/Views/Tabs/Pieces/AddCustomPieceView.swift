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

    // Injected controller; parent owns lifecycle
    @ObservedObject var controller: AddPieceController

    // Event to bubble success to parent (parent decides dismissal)
    var onSave: (() -> Void)?

    // State
    @State private var pieceTitle = ""
    @State private var composer = ""
    @State private var notes: String = ""
    @State private var showingEmptyFieldAlert = false
    @State private var showingDuplicateAlert = false
    @State private var showingSuccessMessage = false
    @State private var showingErrorAlert = false
    @State private var errorMessage = ""

    var body: some View {
        ZStack {
            WaveBackgroundStatic()

            VStack(spacing: 24) {
                AddPieceForm(
                    title: $pieceTitle,
                    composer: $composer
                )
                .padding(.horizontal, 24)
                .padding(.top, 40)

                // Notes
                VStack(alignment: .leading, spacing: 8) {
                    Text("Notes (Optional)")
                        .font(.body)
                        .foregroundColor(.noctuneOnSurface)
                        .padding(.leading, 4)

                    VStack(alignment: .leading, spacing: 8) {
                        ZStack(alignment: .topLeading) {
                            if notes.isEmpty {
                                Text("Add any practice notes, general knowledge or fun facts about this piece...")
                                    .foregroundColor(.noctuneOnSurface.opacity(0.4))
                                    .padding(.horizontal, 16)
                                    .padding(.vertical, 12)
                            }

                            TextEditor(text: $notes)
                                .frame(minHeight: 80)
                                .scrollContentBackground(.hidden)
                                .foregroundColor(.noctuneOnSurface)
                                .padding(.horizontal, 12)
                                .padding(.vertical, 8)
                        }
                        .background(
                            RoundedRectangle(cornerRadius: 24)
                                .fill(.ultraThinMaterial)
                                .overlay(
                                    RoundedRectangle(cornerRadius: 24)
                                        .fill(Color.noctuneSurface.opacity(0.9))
                                )
                        )
                    }
                }
                .padding(.horizontal, 24)
                .padding(.top, 8)

                Spacer()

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
        .alert("Error Adding Piece", isPresented: $showingErrorAlert) {
            Button("OK", role: .cancel) { }
        } message: {
            Text(errorMessage)
        }
    }

    // MARK: - Actions

    private func savePiece() {
        Task { @MainActor in
            let result = await controller.saveCustomPiece(
                title: pieceTitle,
                composer: composer,
                notes: notes,
                instrumentId: instrument.id
            )

            switch result {
            case .success:
                showingSuccessMessage = true
                pieceTitle = ""
                composer = ""
                notes = ""
                DispatchQueue.main.asyncAfter(deadline: .now() + 1.0) {
                    onSave?()
                }
            case .duplicate:
                showingDuplicateAlert = true
            case .validation(let message):
                // Keep your existing empty fields alert messaging
                if message.contains("Please enter both") {
                    showingEmptyFieldAlert = true
                } else {
                    errorMessage = message
                    showingErrorAlert = true
                }
            case .failure(let message):
                errorMessage = message
                showingErrorAlert = true
            }
        }
    }
}
