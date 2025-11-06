//
//  RecordingsListSection.swift
//  Noctune
//
//  Created by Georgia Kanellis on 7/11/2025.
//

import SwiftUI

struct RecordingsListSection: View {
    let piece: MusicPiece
    @ObservedObject var playbackManager: AudioPlaybackManager
    let onRecordingTap: (Recording) -> Void
    let onRecordingDelete: (Recording) -> Void
    
    var body: some View {
        Group {
            // Header
            Section {
                HStack {
                    Text("Recordings")
                        .font(.headline)
                        .foregroundColor(.noctuneOnSurface)
                    
                    Spacer()
                    
                    if piece.hasRecordings {
                        Text("\(piece.recordingCount)")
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
            
            // List or Empty State
            if piece.hasRecordings {
                ForEach(piece.recordings) { recording in
                    RecordingCell(
                        recording: recording,
                        isPlaying: isRecordingPlaying(recording),
                        currentTime: playbackManager.currentRecordingID == recording.id ? playbackManager.currentTime : 0,
                        onTap: { onRecordingTap(recording) }
                    )
                    .listRowBackground(Color.clear)
                    .listRowSeparator(.hidden)
                    .listRowInsets(EdgeInsets(top: 6, leading: 16, bottom: 6, trailing: 16))
                    .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                        Button(role: .destructive) {
                            onRecordingDelete(recording)
                        } label: {
                            Label("Delete", systemImage: "trash")
                        }
                    }
                }
            } else {
                Section {
                    EmptyRecordingsView()
                }
                .listRowBackground(Color.clear)
                .listRowSeparator(.hidden)
                .listRowInsets(EdgeInsets())
            }
        }
    }
    
    private func isRecordingPlaying(_ recording: Recording) -> Bool {
        playbackManager.currentRecordingID == recording.id && playbackManager.isPlaying
    }
}
