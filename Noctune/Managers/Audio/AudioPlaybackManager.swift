//
//  AudioPlaybackManager.swift
//  Noctune
//
//  Created by Georgia Kanellis on 4/11/2025.
//
//  Manages audio playback for recordings
//

import Foundation
import AVFoundation

enum PlaybackError: LocalizedError {
    case fileNotFound
    case audioSessionFailed
    case invalidAudioFile
    case playbackFailed
    
    var errorDescription: String? {
        switch self {
        case .fileNotFound:
            return "Recording file not found. It may have been deleted."
        case .audioSessionFailed:
            return "Failed to configure audio session."
        case .invalidAudioFile:
            return "The recording file is invalid or corrupted."
        case .playbackFailed:
            return "Failed to play recording."
        }
    }
}

class AudioPlaybackManager: NSObject, ObservableObject {
    // MARK: - Published Properties
    
    @Published var isPlaying = false
    @Published var currentTime: TimeInterval = 0
    @Published var duration: TimeInterval = 0
    @Published var currentRecordingID: UUID?
    
    // MARK: - Private Properties
    
    private var audioPlayer: AVAudioPlayer?
    private var playbackTimer: Timer?  // ✅ Using existing timer, not progressTimer
    
    // MARK: - Playback Controls
    
    /// Play a recording from its file URL
    func play(recording: Recording) throws {
        // If already playing this recording, just resume
        if currentRecordingID == recording.id && audioPlayer != nil {
            resume()
            return
        }
        
        // Stop any currently playing audio
        stop()
        
        // Validate file exists
        guard FileManager.default.fileExists(atPath: recording.fileURL.path) else {
            print("❌ File not found at: \(recording.fileURL.path)")
            throw PlaybackError.fileNotFound
        }
        
        print("📁 Attempting to play file at: \(recording.fileURL.path)")
        
        // Request playback capability - coordinator handles session
        do {
            try AudioCoordinator.shared.requestCapabilitySync(.playback)
        } catch {
            print("❌ Audio session error: \(error)")
            throw PlaybackError.audioSessionFailed
        }
        
        // Create audio player
        do {
            audioPlayer = try AVAudioPlayer(contentsOf: recording.fileURL)
        } catch {
            print("❌ Failed to create audio player: \(error)")
            throw PlaybackError.invalidAudioFile
        }
        
        audioPlayer?.delegate = self
        audioPlayer?.prepareToPlay()
        
        // Update state
        currentRecordingID = recording.id
        duration = audioPlayer?.duration ?? 0
        currentTime = 0
        
        // Start playing
        let success = audioPlayer?.play() ?? false
        
        guard success else {
            throw PlaybackError.playbackFailed
        }
        
        isPlaying = true
        updateTime()
        startTimer()
        
        print("▶️ Playing: \(recording.title) (duration: \(formatTime(duration)))")
    }
    
    /// Pause playback
    func pause() {
        guard isPlaying else { return }
        
        audioPlayer?.pause()
        isPlaying = false
        stopTimer()
        
        print("⏸️ Paused playback")
    }
    
    /// Resume playback
    func resume() {
        guard !isPlaying, audioPlayer != nil else { return }
        
        audioPlayer?.play()
        isPlaying = true
        updateTime()
        startTimer()
        
        print("▶️ Resumed playback")
    }
    
    /// Stop playback completely
    func stop() {
        guard audioPlayer != nil else { return }
        
        audioPlayer?.stop()
        audioPlayer = nil
        isPlaying = false
        currentTime = 0
        currentRecordingID = nil
        stopTimer()
        
        // Release playback capability
        Task {
            try? await AudioCoordinator.shared.releaseCapability(.playback)
        }
        
        print("⏹️ Stopped playback")
    }
    
    /// Seek to a specific time in the recording
    func seek(to time: TimeInterval) {
        guard let player = audioPlayer else { return }
        
        player.currentTime = time
        currentTime = time
        
        print("⏩ Seeked to \(formatTime(time))")
    }
    
    // MARK: - Timer Management
    
    private func startTimer() {
        stopTimer()  // Clear any existing timer first
        playbackTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            self?.updateTime()
        }
    }
    
    private func stopTimer() {
        playbackTimer?.invalidate()
        playbackTimer = nil
    }
    
    private func updateTime() {
        guard let player = audioPlayer else { return }
        
        // Clamp currentTime to never exceed duration
        let rawTime = player.currentTime
        currentTime = min(rawTime, duration)
    
        if rawTime >= duration - 0.1 {
            currentTime = duration
        }
    }
    
    // MARK: - Helper Methods
    
    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

// MARK: - AVAudioPlayerDelegate

extension AudioPlaybackManager: AVAudioPlayerDelegate {
    func audioPlayerDidFinishPlaying(_ player: AVAudioPlayer, successfully flag: Bool) {
        if flag {
            print("✅ Finished playing")
            // Set currentTime to exactly the duration for clean 100% progress
            currentTime = duration
        }
        
        // Small delay before resetting so UI shows 100% completion
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.3) {
            // Reset state
            self.isPlaying = false
            self.currentTime = 0
            self.stopTimer()
            
            // Release playback capability
            Task {
                try? await AudioCoordinator.shared.releaseCapability(.playback)
            }
        }
    }
}
