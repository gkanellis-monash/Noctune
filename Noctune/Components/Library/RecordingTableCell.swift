//
//  RecordingTableCell.swift
//  Noctune
//
//  Created by Georgia Kanellis on 28/8/2025
//
//  Custom cell for displaying recordings with playback controls
//

import SwiftUI

struct RecordingCell: View {
    let recording: Recording
    let isPlaying: Bool
    let currentTime: TimeInterval
    let onTap: () -> Void
    
    /// Calculate progress as a value between 0 and 1
    private var progress: Double {
        guard recording.duration > 0 else { return 0 }
        
        let clampedTime = min(currentTime, recording.duration)
        let calculatedProgress = clampedTime / recording.duration
        
        return min(calculatedProgress, 1.0)
    }
    
    var body: some View {
        Button(action: onTap) {
            HStack(spacing: 12) {
                // Play/Pause button
                playPauseButton
                
                // Recording info (left side)
                VStack(alignment: .leading, spacing: 6) {
                    // Recording title
                    Text(recording.title)
                        .font(.body)
                        .fontWeight(.medium)
                        .foregroundColor(.noctuneOnSurface)
                    
                    // Date created
                    Text(recording.dateCreated.formatted(date: .abbreviated, time: .shortened))
                        .font(.caption)
                        .foregroundColor(.noctuneOnSurface.opacity(0.6))
                }
                
                Spacer()
                
                // Timestamp (right side)
                VStack(alignment: .trailing, spacing: 2) {
                    Text(formatDuration(isPlaying ? currentTime : 0))
                        .font(.subheadline)
                        .fontWeight(.medium)
                        .foregroundColor(.noctuneOnSurface)
                    
                    Text(formatDuration(recording.duration))
                        .font(.caption)
                        .foregroundColor(.noctuneOnSurface.opacity(0.6))
                }
            }
            .padding(16)
            .background(
                ZStack {
                   RoundedRectangle(cornerRadius: 24, style: .continuous)
                       .fill(.ultraThinMaterial)
                   RoundedRectangle(cornerRadius: 24, style: .continuous)
                       .fill(Color.noctuneSurface.opacity(0.9))
                    
                    // Progress bar overlay
                    if isPlaying || currentTime > 0 {
                        GeometryReader { geometry in
                            Rectangle()
                                .fill(Color.noctuneAccent.opacity(0.3))
                                .frame(width: geometry.size.width * progress)
                        }
                        .clipShape(RoundedRectangle(cornerRadius: 24, style: .continuous))
                    }
               }
            )
            .contentShape(Rectangle())
        }
        .buttonStyle(.plain)
    }
    
    // MARK: - Subviews
    
    private var playPauseButton: some View {
        ZStack {
            Circle()
                .fill(isPlaying ? Color.noctuneAccent : Color.noctuneOnLanding.opacity(0.1))
                .frame(width: 40, height: 40)
            
            Image(systemName: isPlaying ? "pause.fill" : "play.fill")
                .font(.system(size: 14))
                .foregroundColor(isPlaying ? .noctuneOnAccent : .noctuneOnLanding)
        }
    }
    
    // MARK: - Helpers
    
    private func formatDuration(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

// MARK: - Preview

struct RecordingCell_Previews: PreviewProvider {
    static var previews: some View {
        VStack(spacing: 16) {
            // Not playing
            RecordingCell(
                recording: Recording(
                    title: "Practice Session 1",
                    fileURL: URL(fileURLWithPath: "/test.m4a"),
                    duration: 625,
                    dateCreated: Date()
                ),
                isPlaying: false,
                currentTime: 0,
                onTap: {}
            )
            
            // Playing at 40%
            RecordingCell(
                recording: Recording(
                    title: "Morning Warmup",
                    fileURL: URL(fileURLWithPath: "/test.m4a"),
                    duration: 625,
                    dateCreated: Date()
                ),
                isPlaying: true,
                currentTime: 250,
                onTap: {}
            )
        }
        .padding()
        .background(Color.noctunePrimaryBackground)
    }
}

