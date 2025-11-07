//
//  PieceDetailView.swift
//  Noctune
//
//  Created by Georgia Kanellis on 18/9/2025.
//

import SwiftUI
import AVFoundation

struct PieceDetailView: View {
    let piece: MusicPiece
    let instrument: Instrument
    
    @EnvironmentObject var recordingContext: RecordingContext
    @Binding var selectedTab: TabItem
    @Environment(\.dismiss) var dismiss
    
    // Playback manager
    @StateObject private var playbackManager = AudioPlaybackManager()
    
    // Data manager to handle updates
    @StateObject private var pieceDataManager = MusicPieceDataManager.shared
    
    // Delete confirmation
    @State private var recordingToDelete: Recording?
    @State private var showingDeleteAlert = false
    @State private var showingShakeDeleteAlert = false
    
    // Get the latest piece data with recordings
    private var currentPiece: MusicPiece {
        pieceDataManager.items.first(where: { $0.id == piece.id }) ?? piece
    }
    
    var body: some View {
        ZStack {
            WaveBackgroundStatic()
            
            List {
                // MARK: - Header Section
                Section {
                    PieceHeaderSection(piece: currentPiece)
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0))
                
                dividerSection
                
                // MARK: - Metadata Section
                if hasMetadata {
                    Section {
                        PieceMetadataSection(piece: currentPiece)
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets())
                    
                    dividerSection
                }
                
                // MARK: - Notes Section
                if let notes = currentPiece.notes, !notes.isEmpty {
                    Section {
                        PieceNotesSection(notes: notes)
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets())
                    
                    dividerSection
                }
                
                // MARK: - Recordings Section
                RecordingsListSection(
                    piece: currentPiece,
                    playbackManager: playbackManager,
                    onRecordingTap: handleRecordingTap,
                    onRecordingDelete: { recording in
                        recordingToDelete = recording
                        showingDeleteAlert = true
                    }
                )
                
                // MARK: - Bottom Spacer for Floating Button
                Section {
                    Color.clear.frame(height: 100)
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets())
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .onAppear {
                debugRecordings()
                setupAudioSession()
            }
            
            // MARK: - Floating Record Button
            FloatingRecordButton(
                piece: currentPiece,
                recordingContext: recordingContext,
                selectedTab: $selectedTab
            )
        }
        .navigationTitle(currentPiece.title)
        .navigationBarTitleDisplayMode(.inline)
        .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
        .alert(
            recordingToDelete?.deleteConfirmationTitle ?? "Delete Recording?",
            isPresented: $showingDeleteAlert
        ) {
            Button("Cancel", role: .cancel) {
                recordingToDelete = nil
            }
            Button(recordingToDelete?.deleteButtonText ?? "Delete", role: .destructive) {
                confirmDelete()
            }
        } message: {
            if let recording = recordingToDelete {
                Text(recording.deleteConfirmationMessage)
            }
        }
        .onDisappear {
            playbackManager.stop()
        }
        .onShake {
            if currentPiece.hasRecordings {
                showingShakeDeleteAlert = true
            }
        }
        .alert("Delete All Recordings?", isPresented: $showingShakeDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete All", role: .destructive) {
                deleteAllRecordings()
            }
        } message: {
            Text("This will permanently delete all \(currentPiece.recordings.count) recording\(currentPiece.recordings.count == 1 ? "" : "s") for \(currentPiece.title). This action cannot be undone.")
        }
    }
    
    // MARK: - Computed Properties
    
    private var hasMetadata: Bool {
        currentPiece.keySignature != nil ||
        currentPiece.timeSignature != nil ||
        currentPiece.difficulty != nil
    }
    
    private var dividerSection: some View {
        Section {
            Divider().padding(.horizontal)
        }
        .listRowBackground(Color.clear)
        .listRowSeparator(.hidden)
        .listRowInsets(EdgeInsets())
    }
    
    // MARK: - Actions
    
    private func setupAudioSession() {
        Task {
            try? AVAudioSession.sharedInstance().setCategory(.playback)
            try? AVAudioSession.sharedInstance().setActive(true)
        }
    }
    
    private func debugRecordings() {
        print("🔍 Debugging recordings for: \(currentPiece.title)")
        print("📊 Total recordings: \(currentPiece.recordings.count)")
        
        for recording in currentPiece.recordings {
            print("---")
            print("📝 Title: \(recording.title)")
            print("📁 File URL: \(recording.fileURL)")
            print("📁 File path: \(recording.fileURL.path)")
        }
        
        let documentsPath = FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
        print("📂 Documents directory: \(documentsPath.path)")
        
        do {
            let files = try FileManager.default.contentsOfDirectory(atPath: documentsPath.path)
            print("📂 Files in documents:")
            for file in files {
                if file.hasSuffix(".m4a") {
                    print("  🎵 \(file)")
                }
            }
        } catch {
            print("❌ Failed to list files: \(error)")
        }
    }
    
    private func confirmDelete() {
        guard let recording = recordingToDelete else { return }
        
        if playbackManager.currentRecordingID == recording.id {
            playbackManager.stop()
        }
        
        withAnimation {
            let success = pieceDataManager.deleteRecording(recording, from: currentPiece)
            print(success ? "✅ Recording deleted: \(recording.title)" : "❌ Failed to delete recording")
        }
        
        recordingToDelete = nil
    }
    
    private func handleRecordingTap(_ recording: Recording) {
        do {
            if playbackManager.currentRecordingID == recording.id && playbackManager.isPlaying {
                playbackManager.pause()
            } else if playbackManager.currentRecordingID == recording.id && !playbackManager.isPlaying {
                playbackManager.resume()
            } else {
                try playbackManager.play(recording: recording)
            }
        } catch {
            print("❌ Failed to play recording: \(error.localizedDescription)")
        }
    }
    
    private func deleteAllRecordings() {
        playbackManager.stop()
        
        let recordingsToDelete = currentPiece.recordings
        
        withAnimation {
            for recording in recordingsToDelete {
                let success = pieceDataManager.deleteRecording(recording, from: currentPiece)
                print(success ? "✅ Deleted: \(recording.title)" : "❌ Failed: \(recording.title)")
            }
        }
        
        print("🗑️ Deleted \(recordingsToDelete.count) recordings from \(currentPiece.title)")
    }
}
