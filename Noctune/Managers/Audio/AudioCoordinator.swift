//
//  AudioCoordinator.swift
//  Noctune
//
//  Created by Georgia Kanellis on 6/11/2025.
//

import AVFoundation

// Individual audio capabilities that can be requested
enum AudioCapability {
    case recording
    case playback
    case metronome
    case tuner
    case tuningFork
}

// Combined audio modes (managed internally by coordinator)
enum AudioMode: Equatable {
    case idle
    case recording
    case playback
    case metronome
    case tuner
    case tuningFork
    case recordingWithMetronome
    case recordingWithTuner
    case recordingWithTuningFork
    
    var sessionCategory: AVAudioSession.Category {
        switch self {
        case .idle:
            return .playback
        case .recording, .recordingWithMetronome, .recordingWithTuner, .recordingWithTuningFork:
            return .playAndRecord
        case .playback, .metronome, .tuningFork:
            return .playback
        case .tuner:
            return .record
        }
    }
    
    var sessionOptions: AVAudioSession.CategoryOptions {
        switch self {
        case .recording, .recordingWithMetronome, .recordingWithTuner, .recordingWithTuningFork:
            return [.defaultToSpeaker, .allowBluetoothHFP]
        default:
            return []
        }
    }
    
    var isRecording: Bool {
        switch self {
        case .recording, .recordingWithMetronome, .recordingWithTuner, .recordingWithTuningFork:
            return true
        default:
            return false
        }
    }
}

actor AudioCoordinator {
    static let shared = AudioCoordinator()
    
    private var currentMode: AudioMode = .idle
    private var activeCapabilities: Set<AudioCapability> = []
    
    private init() {}
    
    // MARK: - Public API (Capability-Based)
    
    /// Request to start using a capability
    func requestCapability(_ capability: AudioCapability) async throws {
        print("🎛️ Request: Add \(capability)")
        
        // Add capability to active set
        activeCapabilities.insert(capability)
        
        // Determine the correct mode based on active capabilities
        let newMode = calculateMode(from: activeCapabilities)
        
        // Transition to new mode
        try await transitionTo(newMode)
    }
    
    /// Request to stop using a capability
    func releaseCapability(_ capability: AudioCapability) async throws {
        print("🎛️ Request: Remove \(capability)")
        
        // Remove capability from active set
        activeCapabilities.remove(capability)
        
        // Determine the new mode based on remaining capabilities
        let newMode = calculateMode(from: activeCapabilities)
        
        // Transition to new mode
        try await transitionTo(newMode)
    }
    
    func getCurrentMode() -> AudioMode {
        return currentMode
    }
    
    func resetToIdle() async {
        do {
            activeCapabilities.removeAll()
            try await transitionTo(.idle)
            print("🎛️ AudioCoordinator: Reset to idle")
        } catch {
            print("❌ AudioCoordinator: Failed to reset - \(error)")
        }
    }
    
    // MARK: - Synchronous Wrappers
    
    nonisolated func requestCapabilitySync(_ capability: AudioCapability) throws {
        let semaphore = DispatchSemaphore(value: 0)
        var capturedError: Error?
        
        Task {
            do {
                try await self.requestCapability(capability)
            } catch {
                capturedError = error
            }
            semaphore.signal()
        }
        
        semaphore.wait()
        
        if let error = capturedError {
            throw error
        }
    }
    
    nonisolated func releaseCapabilitySync(_ capability: AudioCapability) throws {
        let semaphore = DispatchSemaphore(value: 0)
        var capturedError: Error?
        
        Task {
            do {
                try await self.releaseCapability(capability)
            } catch {
                capturedError = error
            }
            semaphore.signal()
        }
        
        semaphore.wait()
        
        if let error = capturedError {
            throw error
        }
    }
    
    nonisolated func getCurrentModeSync() -> AudioMode {
        let semaphore = DispatchSemaphore(value: 0)
        var mode: AudioMode = .idle
        
        Task {
            mode = await self.getCurrentMode()
            semaphore.signal()
        }
        
        semaphore.wait()
        return mode
    }
    
    // MARK: - Private Logic
    
    private func calculateMode(from capabilities: Set<AudioCapability>) -> AudioMode {
        // Priority order: Recording takes precedence
        let hasRecording = capabilities.contains(.recording)
        let hasMetronome = capabilities.contains(.metronome)
        let hasTuner = capabilities.contains(.tuner)
        let hasTuningFork = capabilities.contains(.tuningFork)
        let hasPlayback = capabilities.contains(.playback)
        
        // Determine combined mode based on active capabilities
        if hasRecording && hasMetronome {
            return .recordingWithMetronome
        } else if hasRecording && hasTuner {
            return .recordingWithTuner
        } else if hasRecording && hasTuningFork {
            return .recordingWithTuningFork
        } else if hasRecording {
            return .recording
        } else if hasTuner {
            return .tuner
        } else if hasMetronome {
            return .metronome
        } else if hasTuningFork {
            return .tuningFork
        } else if hasPlayback {
            return .playback
        } else {
            return .idle
        }
    }
    
    private func transitionTo(_ newMode: AudioMode) async throws {
        // Skip if already in this mode
        guard currentMode != newMode else {
            print("🎛️ AudioCoordinator: Already in \(currentMode)")
            return
        }
        
        print("🎛️ AudioCoordinator: \(currentMode) → \(newMode)")
        
        let audioSession = AVAudioSession.sharedInstance()
        
        // Special handling for certain transitions
        if currentMode.isRecording && !newMode.isRecording {
            // Recording is stopping - allow brief settle time
            try? await Task.sleep(nanoseconds: 50_000_000) // 0.05 seconds
        }
        
        // Tuner → playback needs extra time
        if currentMode == .tuner && (newMode == .playback || newMode == .tuningFork || newMode == .metronome) {
            try? await Task.sleep(nanoseconds: 100_000_000) // 0.1 seconds
        }
        
        // Configure session for new mode
        try audioSession.setCategory(
            newMode.sessionCategory,
            mode: .default,
            options: newMode.sessionOptions
        )
        
        // Activate if not idle
        if newMode != .idle {
            try audioSession.setActive(true, options: [])
        } else {
            try audioSession.setActive(false, options: .notifyOthersOnDeactivation)
        }
        
        currentMode = newMode
        print("✅ AudioCoordinator: Session configured for \(newMode)")
    }
}

enum AudioCoordinatorError: LocalizedError {
    case coordinatorDeallocated
    case invalidTransition
    
    var errorDescription: String? {
        switch self {
        case .coordinatorDeallocated:
            return "Audio coordinator was deallocated"
        case .invalidTransition:
            return "Invalid audio mode transition"
        }
    }
}
