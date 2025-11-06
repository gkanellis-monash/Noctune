//
//  SaveRecordingSheet.swift
//  Noctune
//
//  Created by Georgia Kanellis on 4/11/2025.
//  Sheet for saving recordings to existing or new pieces
//

import SwiftUI

extension SaveRecordingSheet.SaveOption: SegmentDisplayable {
    var displayContent: AnyView {
        AnyView(Text(rawValue))
    }
}

struct SaveRecordingSheet: View {
    let instrument: Instrument
    let recordingDuration: TimeInterval
    let preselectedPiece: MusicPiece?
    let onSaveSuccess: () -> Void
    
    @ObservedObject var recordingManager: AudioRecordingManager
    @Environment(\.dismiss) var dismiss
    @EnvironmentObject var recordingContext: RecordingContext
    
    // Data manager
    private var pieceDataManager: MusicPieceDataManager {
        MusicPieceDataManager.shared
    }
    // State for user input
    @State private var recordingTitle: String = ""
    @State private var saveOption: SaveOption = .existingPiece
    @State private var selectedPiece: MusicPiece?
    @State private var instrumentPieces: [MusicPiece] = []
    
    // State for creating new piece
    @State private var newPieceTitle: String = ""
    @State private var newPieceComposer: String = ""
    @State private var newPieceNotes: String = ""
    
    // Alert states
    @State private var showingError = false
    @State private var errorMessage = ""
    
    enum SaveOption: String, CaseIterable {
        case existingPiece = "Existing Piece"
        case newPiece = "New Piece"
    }

    
    var body: some View {
        let _ = print("📐 SaveSheet frame debug")

        NavigationStack {
            ZStack {
                // Translucent background color with blur
                Color.noctunePrimaryBackground
                    .opacity(0.9)
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(spacing: 24) {
                        // MARK: - Recording Title Section
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Recording Title")
                                .font(.headline)
                                .foregroundColor(.noctuneOnSurface)
                            
                            CustomTextField(
                                placeholder: "Morning Practice - Take 3",
                                text: $recordingTitle
                            )
                            .autocorrectionDisabled(true)
                            .textInputAutocapitalization(.words)
                            
                            // Duration as subtitle
                            HStack(spacing: 6) {
                                Image(systemName: "clock.fill")
                                    .font(.caption2)
                                    .foregroundColor(.noctuneAccent)
                                Text("Duration:")
                                    .font(.caption)
                                    .foregroundColor(.noctuneOnSurface.opacity(0.6))
                                Text(formatTime(recordingDuration))
                                    .font(.system(.caption, design: .monospaced))
                                    .fontWeight(.medium)
                                    .foregroundColor(.noctuneOnSurface)
                            }
                        }
                        .padding(.horizontal)
                        .padding(.top, 8)
                        
                        // MARK: - Save Option Picker
                        VStack(alignment: .leading, spacing: 12) {
                            Text("Save To")
                                .font(.headline)
                                .foregroundColor(.noctuneOnSurface)
                                .padding(.horizontal)
                            
                            SegmentedControl(
                                options: SaveOption.allCases,
                                selection: $saveOption
                            )
                            .padding(.horizontal)
                        }
                        
                        // MARK: - Content Based on Selection
                        if saveOption == .existingPiece {
                            DropdownPicker(
                                items: instrumentPieces,
                                selection: $selectedPiece,
                                placeholder: "Select a piece...",
                                titleKeyPath: \.title,
                                subtitleKeyPath: \.composer
                            )
                            .padding(.horizontal)
                        } else {
                            newPieceSection
                        }
                        
                        // MARK: - Save Button
                        Button(action: saveRecording) {
                            HStack {
                                Image(systemName: "checkmark.circle.fill")
                                    .font(.title3)
                                Text("Save Recording")
                                    .fontWeight(.semibold)
                            }
                            .foregroundColor(.noctuneOnAccent)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.noctuneAccent)
                            .cornerRadius(25)
                            .shadow(color: Color.noctuneOnLanding.opacity(0.2), radius: 8, x: 0, y: 4)
                        }
                        .disabled(!canSave)
                        .opacity(canSave ? 1.0 : 0.5)
                        .padding(.horizontal)
                        .padding(.top, 8)
                        
                        // Bottom spacer
                        Color.clear.frame(height: 20)
                    }
                    .fixedSize(horizontal: false, vertical: true)  // ← NEW: Prevent NaN from flexible sizing
                }
            }
            .navigationTitle("Save Recording")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(.noctuneOnSurface)
                            .padding(8)
                    }
                    .foregroundColor(.noctuneOnSurface)
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
            .background(.ultraThinMaterial)
            .alert("Error", isPresented: $showingError) {
                Button("OK", role: .cancel) { }
            } message: {
                Text(errorMessage)
            }
        }
        .onAppear {
            print("📋 SaveSheet appeared")
            
            // Load pieces into @State (computed once, not on every access)
            instrumentPieces = pieceDataManager.getPieces(for: instrument.id)
            print("📚 Loaded \(instrumentPieces.count) pieces for \(instrument.name)")
            
            generateDefaultRecordingTitle()
            
            if let preselected = preselectedPiece {
                selectedPiece = preselected
                print("🎯 Pre-selected piece: \(preselected.title)")
            }
            
            print("📋 SaveSheet onAppear complete")
        }
    }
    
    // MARK: - Subviews
    
    private var newPieceSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("New Piece Details")
                .font(.headline)
                .foregroundColor(.noctuneOnSurface)
                .padding(.horizontal)
            
            VStack(spacing: 12) {
                CustomTextField(
                    placeholder: "Piece Title",
                    text: $newPieceTitle
                )
                .autocorrectionDisabled(true)
                .textInputAutocapitalization(.words)
                
                CustomTextField(
                    placeholder: "Composer",
                    text: $newPieceComposer
                )
                .autocorrectionDisabled(true)
                .textInputAutocapitalization(.words)
                
                // Notes field
                VStack(alignment: .leading, spacing: 8) {
                    ZStack(alignment: .topLeading) {
                        if newPieceNotes.isEmpty {
                            Text("Notes (optional)")
                                .foregroundColor(.noctuneOnSurface.opacity(0.4))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                        }
                        
                        TextEditor(text: $newPieceNotes)
                            .frame(minHeight: 80)
                            .scrollContentBackground(.hidden)
                            .foregroundColor(.noctuneOnSurface)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(.ultraThinMaterial)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.noctuneSurface.opacity(0.9))
                            )
                    )
                }
            }
            .padding(.horizontal)
            
            Text("A new piece will be created with this recording attached")
                .font(.caption)
                .foregroundColor(.noctuneOnSurface.opacity(0.6))
                .padding(.horizontal)
        }
    }

    // MARK: - Computed Properties
    
    private var canSave: Bool {
        // Recording title is always required
        guard !recordingTitle.trimmingCharacters(in: .whitespaces).isEmpty else {
            return false
        }
        
        // Validate based on save option
        switch saveOption {
        case .existingPiece:
            return selectedPiece != nil
        case .newPiece:
            return !newPieceTitle.trimmingCharacters(in: .whitespaces).isEmpty &&
                   !newPieceComposer.trimmingCharacters(in: .whitespaces).isEmpty
        }
    }
    
    // MARK: - Actions
    
    private func saveRecording() {
        do {
            // Generate sanitized filename
            let sanitizedTitle = sanitizeFilename(recordingTitle)
            let filename = "\(sanitizedTitle)_\(UUID().uuidString).m4a"
            
            // Save the audio file (this doesn't change recording state)
            let fileURL = try recordingManager.saveRecording(as: filename)
            
            // Create Recording object
            let recording = Recording(
                title: recordingTitle,
                fileURL: fileURL,
                duration: recordingDuration,
                dateCreated: Date()
            )
            
            // Handle based on save option
            switch saveOption {
            case .existingPiece:
                try saveToExistingPiece(recording: recording)
                
            case .newPiece:
                try saveToNewPiece(recording: recording)
            }
            
            print("✅ Recording saved successfully")
            
            recordingContext.clearPreselection()
            print("🧹 Cleared preselection after save")
            
            onSaveSuccess()
            
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
                dismiss()
            }
            
        } catch {
            errorMessage = "Failed to save recording: \(error.localizedDescription)"
            showingError = true
            print("❌ Save error: \(error)")
        }
    }

    
    private func saveToExistingPiece(recording: Recording) throws {
        guard let piece = selectedPiece else {
            throw SaveError.noPieceSelected
        }
        
        
        // Add recording to the piece using data manager
        let success = pieceDataManager.addRecording(recording, to: piece)
        
        if !success {
            throw SaveError.saveFailed
        }
        
        print("📎 Recording attached to: \(piece.title)")
        print("🎵 Recording: \(recording.title)")
    }
    
    private func saveToNewPiece(recording: Recording) throws {
        let trimmedTitle = newPieceTitle.trimmingCharacters(in: .whitespaces)
        let trimmedComposer = newPieceComposer.trimmingCharacters(in: .whitespaces)
        
        guard !trimmedTitle.isEmpty, !trimmedComposer.isEmpty else {
            throw SaveError.invalidPieceData
        }
        
        // Create new piece with recording
        let newPiece = MusicPiece(
            title: trimmedTitle,
            composer: trimmedComposer,
            instrumentId: instrument.id,
            isCustom: true,
            notes: newPieceNotes.isEmpty ? nil : newPieceNotes,
            recordings: [recording]
        )
        
        let success = pieceDataManager.addPiece(newPiece)
        
        if !success {
            throw SaveError.pieceAlreadyExists
        }
        
        print("✨ Created new piece: \(newPiece.title)")
        print("📎 Recording attached: \(recording.title)")
    }
    
    // MARK: - Helper Methods
    
    private func generateDefaultRecordingTitle() {
        let formatter = DateFormatter()
        formatter.dateStyle = .medium
        formatter.timeStyle = .short
        recordingTitle = "Recording - \(formatter.string(from: Date()))"
    }
    
    private func sanitizeFilename(_ name: String) -> String {
        let invalidCharacters = CharacterSet(charactersIn: ":/\\?%*|\"<>")
        return name
            .components(separatedBy: invalidCharacters)
            .joined(separator: "_")
            .replacingOccurrences(of: " ", with: "_")
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

// MARK: - Save Error

enum SaveError: LocalizedError {
    case noPieceSelected
    case invalidPieceData
    case pieceAlreadyExists
    case saveFailed
    
    var errorDescription: String? {
        switch self {
        case .noPieceSelected:
            return "Please select a piece to attach this recording to"
        case .invalidPieceData:
            return "Please fill in all required fields for the new piece"
        case .pieceAlreadyExists:
            return "A piece with this title and composer already exists"
        case .saveFailed:
            return "Failed to save recording to piece"
        }
    }
}
