//
//  PieceDetailView.swift
//  Noctune
//
//  Created by Georgia Kanellis on 18/9/2025.
//  Displays detailed information about a music piece and its recordings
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
            WaveBackground()
            
            List {
                // MARK: - Header Section
                Section {
                    pieceHeaderSection
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets(top: 0, leading: 0, bottom: 0, trailing: 0))
                
                // Divider
                Section {
                    Divider()
                        .padding(.horizontal)
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets())
                
                // MARK: - Metadata Section
                if hasMetadata {
                    Section {
                        metadataSection
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets())
                    
                    // Divider
                    Section {
                        Divider()
                            .padding(.horizontal)
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets())
                }
                
                // MARK: - Notes Section
                if let notes = currentPiece.notes, !notes.isEmpty {
                    Section {
                        notesSection(notes: notes)
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets())
                    
                    // Divider
                    Section {
                        Divider()
                            .padding(.horizontal)
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets())
                }
                
                // MARK: - Recordings Section Header
                Section {
                    HStack {
                        Text("Recordings")
                            .font(.headline)
                            .foregroundColor(.noctuneOnSurface)
                        
                        Spacer()
                        
                        if currentPiece.hasRecordings {
                            Text("\(currentPiece.recordingCount)")
                                .font(.caption)
                                .foregroundColor(.noctuneOnSurface.opacity(0.7))
                                .padding(.horizontal, 8)
                                .padding(.vertical, 4)
                                .background(Color.noctuneSurface.opacity(0.5))
                                .cornerRadius(8)
                        }
                    }
                    .padding(.horizontal)
                    .padding(.top, 8)
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets())
                
                // MARK: - Recordings List or Empty State
                if currentPiece.hasRecordings {
                    ForEach(currentPiece.recordings) { recording in
                        RecordingCell(
                            recording: recording,
                            isPlaying: isRecordingPlaying(recording),
                            currentTime: playbackManager.currentRecordingID == recording.id ? playbackManager.currentTime : 0,
                            onTap: { handleRecordingTap(recording) }
                        )
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                        .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                            Button(role: .destructive) {
                                recordingToDelete = recording
                                showingDeleteAlert = true
                            } label: {
                                Label("Delete", systemImage: "trash")
                            }
                        }
                    }
                } else {
                    Section {
                        emptyRecordingsState
                    }
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets())
                }
                
                // MARK: - Bottom Spacer for Floating Button
                Section {
                    Color.clear
                        .frame(height: 100)
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets())
            }
            .listStyle(.plain)
            .scrollContentBackground(.hidden)
            .onAppear {
                debugRecordings()
                Task {
                    try? AVAudioSession.sharedInstance().setCategory(.playback)
                    try? AVAudioSession.sharedInstance().setActive(true)
                }
            }
            
            // MARK: - Floating Record Button
            VStack {
                Spacer()
                
                ZStack {
                    // Blur layer
                    Rectangle()
                        .fill(.ultraThinMaterial)
                    
                    // Fade gradient overlay on top of blur
                    LinearGradient(
                        gradient: Gradient(stops: [
                            .init(color: .clear, location: 0.0),
                            .init(color: Color.noctuneSecondaryBackground.opacity(0.7), location: 0.4),
                            .init(color: Color.noctuneSecondaryBackground.opacity(0.9), location: 1.0)
                        ]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                }
                .frame(height: 160)
                .mask(
                    LinearGradient(
                        gradient: Gradient(colors: [.clear, .black]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .allowsHitTesting(false)
            }
            
            // MARK: - Floating Record Button
            VStack {
                Spacer()
                
                recordButton
                    .padding(.horizontal, 24)
                    .padding(.bottom, 34)
            }
        }
        .navigationTitle(currentPiece.title)
        .navigationBarTitleDisplayMode(.inline)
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
            // Stop playback when leaving the view
            playbackManager.stop()
        }
        .onShake {
            print("🪇 Shaking: Time to delete all recordings in \(currentPiece.title)")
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
    
    /// Check if piece has any metadata to display
    private var hasMetadata: Bool {
        currentPiece.keySignature != nil ||
        currentPiece.timeSignature != nil ||
        currentPiece.difficulty != nil
    }
    
    // MARK: - View Components
    
    /// Header showing composer and piece type
    private var pieceHeaderSection: some View {
        VStack(alignment: .leading, spacing: 8) {
            // Composer
            HStack {
                Image(systemName: "person.fill")
                    .foregroundColor(.noctuneAccent)
                Text(currentPiece.composer)
                    .font(.title3)
                    .fontWeight(.semibold)
                    .foregroundColor(.noctuneOnSurface)
            }
            
            // Piece type indicator
            HStack {
                Image(systemName: "music.note")
                    .foregroundColor(.noctuneAccent)
                Text(currentPiece.isCustom ? " Custom Piece" : " From Library")
                    .font(.subheadline)
                    .foregroundColor(.noctuneOnSurface.opacity(0.7))
            }
            
            // Date added
            HStack {
                Image(systemName: "calendar")
                    .foregroundColor(.noctuneAccent)
                Text("Added \(currentPiece.dateCreated.formatted(date: .abbreviated, time: .omitted))")
                    .font(.subheadline)
                    .foregroundColor(.noctuneOnSurface.opacity(0.7))
            }
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
    
    /// Metadata section showing key, time signature, difficulty
    private var metadataSection: some View {
        VStack(alignment: .leading, spacing: 16) {
            Text("Piece Information")
                .font(.headline)
                .foregroundColor(.noctuneOnSurface)
                .padding(.horizontal)
            
            VStack(spacing: 12) {
                if let keySignature = currentPiece.keySignature {
                    MetadataRow(
                        icon: "key.fill",
                        label: "Key Signature",
                        value: keySignature
                    )
                }
                
                if let timeSignature = currentPiece.timeSignature {
                    MetadataRow(
                        icon: "metronome.fill",
                        label: "Time Signature",
                        value: timeSignature
                    )
                }
                
                if let difficulty = currentPiece.difficulty {
                    MetadataRow(
                        icon: "chart.bar.fill",
                        label: "Difficulty",
                        value: difficulty
                    )
                }
            }
        }
        .padding(.vertical, 8)
    }
    
    /// Notes section
    private func notesSection(notes: String) -> some View {
        VStack(alignment: .leading, spacing: 12) {
            Text("Notes")
                .font(.headline)
                .foregroundColor(.noctuneOnSurface)
            
            Text(notes)
                .font(.body)
                .foregroundColor(.noctuneOnSurface.opacity(0.8))
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(Color.noctuneSurface.opacity(0.5))
                .cornerRadius(12)
        }
        .padding(.horizontal)
        .padding(.vertical, 8)
    }
    
    /// Check if a recording is currently playing
    private func isRecordingPlaying(_ recording: Recording) -> Bool {
        playbackManager.currentRecordingID == recording.id && playbackManager.isPlaying
    }
    
    /// Empty state when no recordings
    private var emptyRecordingsState: some View {
        VStack(spacing: 12) {
            Image(systemName: "waveform")
                .font(.system(size: 40))
                .foregroundColor(.noctuneOnSurface.opacity(0.5))
            
            Text("No recordings yet")
                .font(.headline)
                .foregroundColor(.noctuneOnSurface)
            
            Text("Tap the record button below to create your first recording")
                .font(.caption)
                .foregroundColor(.noctuneOnSurface.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .background(
            ZStack {
               RoundedRectangle(cornerRadius: 24, style: .continuous)
                   .fill(.ultraThinMaterial)
               RoundedRectangle(cornerRadius: 24, style: .continuous)
                   .fill(Color.noctuneSurface.opacity(0.6))
           }
        )
        .padding(.horizontal)
    }
    
    /// Record button
    private var recordButton: some View {
        Button(action: {
            // Set the preselected piece
            recordingContext.setPreselectedPiece(currentPiece)
            
            // Switch to record tab
            selectedTab = .record
        }) {
            HStack {
                Image(systemName: "mic.fill")
                    .font(.title3)
                Text("Record")
                    .fontWeight(.semibold)
            }
            .foregroundColor(.noctuneOnAccent)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.noctuneAccent)
            .cornerRadius(25)
            .shadow(color: Color.noctuneOnLanding.opacity(0.2), radius: 8, x: 0, y: 4)
        }
    }
    
    // MARK: - Namespace for animations
    @Namespace private var namespace
    
    // MARK: - Actions
    
    /// Debug method to check recording files
    private func debugRecordings() {
        print("🔍 Debugging recordings for: \(currentPiece.title)")
        print("📊 Total recordings: \(currentPiece.recordings.count)")
        
        for recording in currentPiece.recordings {
            print("---")
            print("📝 Title: \(recording.title)")
            print("📁 File URL: \(recording.fileURL)")
            print("📁 File path: \(recording.fileURL.path)")
        }
        
        // List all files in documents directory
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
    
    /// Confirm and delete a recording
    private func confirmDelete() {
        guard let recording = recordingToDelete else { return }
        
        // Stop playback if we're deleting the currently playing recording
        if playbackManager.currentRecordingID == recording.id {
            playbackManager.stop()
        }
        
        withAnimation {
            let success = pieceDataManager.deleteRecording(recording, from: currentPiece)
            
            if success {
                print("✅ Recording deleted: \(recording.title)")
            } else {
                print("❌ Failed to delete recording")
            }
        }
        
        recordingToDelete = nil
    }
    
    /// Handle tapping on a recording
    private func handleRecordingTap(_ recording: Recording) {
        do {
            // If this recording is playing, pause it
            if playbackManager.currentRecordingID == recording.id && playbackManager.isPlaying {
                playbackManager.pause()
            }
            // If this recording is paused, resume it
            else if playbackManager.currentRecordingID == recording.id && !playbackManager.isPlaying {
                playbackManager.resume()
            }
            // Otherwise, start playing this recording
            else {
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
                
                if success {
                    print("✅ Deleted recording: \(recording.title)")
                } else {
                    print("❌ Failed to delete recording: \(recording.title)")
                }
            }
        }
        
        print("🗑️ Shake deleted all \(recordingsToDelete.count) pieces from \(currentPiece.title)")
    }
}
