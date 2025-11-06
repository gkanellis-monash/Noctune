//
//  AudioRecordingManager.swift
//  Noctune
//

import Foundation
import AVFoundation

class AudioRecordingManager: NSObject, ObservableObject {
    // MARK: - Published Properties
    
    @Published var isRecording = false
    @Published var isPaused = false
    @Published var recordingDuration: TimeInterval = 0
    @Published var hasRecording = false
    @Published var permissionGranted = false
    @Published var maxDurationReached = false
    
    // MARK: - Private Properties
    
    private var audioRecorder: AVAudioRecorder?
    private var recordingTimer: Timer?
    private var recordingStartTime: Date?
    private var pausedDuration: TimeInterval = 0
    private var pauseStartTime: Date?
    
    private let MAX_RECORDING_DURATION: TimeInterval = 90 * 60
    
    // Current recording file URL
    private(set) var currentRecordingURL: URL?
    
    // MARK: - Audio Settings
    
    private let audioSettings: [String: Any] = [
        AVFormatIDKey: Int(kAudioFormatMPEG4AAC),
        AVSampleRateKey: 44100.0,
        AVNumberOfChannelsKey: 2,
        AVEncoderAudioQualityKey: AVAudioQuality.high.rawValue
    ]
    
    // MARK: - Initialization
    
    override init() {
        super.init()
        checkPermissions()
    }
    
    // MARK: - Pre-warming
    //avoid first-time lag
    func prewarmRecordingSystem() {
        guard permissionGranted else { return }
        
        DispatchQueue.global(qos: .utility).async { [weak self] in
            guard let self = self else { return }
            
            do {
                // Create temporary file
                let tempURL = self.getDocumentsDirectory()
                    .appendingPathComponent("prewarm_temp.m4a")
                
                // Create recorder to initialize AVFoundation recording infrastructure
                let tempRecorder = try AVAudioRecorder(url: tempURL, settings: self.audioSettings)
                tempRecorder.prepareToRecord()
                
                // Brief recording to fully initialize pipeline
                tempRecorder.record()
                Thread.sleep(forTimeInterval: 0.05)
                tempRecorder.stop()
                
                // Delete temp file
                try? FileManager.default.removeItem(at: tempURL)
                
                DispatchQueue.main.async {
                    print("🎙️ Recording system pre-warmed")
                }
            } catch {
                print("⚠️ Failed to pre-warm recording system: \(error)")
            }
        }
    }
    
    // MARK: - Permission Handling
    
    /// Check and request microphone permissions
    func checkPermissions() {
        if #available(iOS 17.0, *) {
            switch AVAudioApplication.shared.recordPermission {
            case .granted:
                permissionGranted = true
                print("🎤 Microphone permission granted")
                
            case .denied:
                permissionGranted = false
                print("❌ Microphone permission denied")
                
            case .undetermined:
                AVAudioApplication.requestRecordPermission { [weak self] granted in
                    DispatchQueue.main.async {
                        self?.permissionGranted = granted
                        print(granted ? "🎤 Microphone permission granted" : "❌ Microphone permission denied")
                    }
                }
                
            @unknown default:
                permissionGranted = false
            }
        } else {
            // Fallback for iOS 16 and earlier
            switch AVAudioSession.sharedInstance().recordPermission {
            case .granted:
                permissionGranted = true
                print("🎤 Microphone permission granted")
                
            case .denied:
                permissionGranted = false
                print("❌ Microphone permission denied")
                
            case .undetermined:
                AVAudioSession.sharedInstance().requestRecordPermission { [weak self] granted in
                    DispatchQueue.main.async {
                        self?.permissionGranted = granted
                        print(granted ? "🎤 Microphone permission granted" : "❌ Microphone permission denied")
                    }
                }
                
            @unknown default:
                permissionGranted = false
            }
        }
    }
    
    // MARK: - Recording Controls
    
    /// Start a new recording
    func startRecording() throws {
        guard permissionGranted else {
            throw RecordingError.permissionDenied
        }
        
        // Audio session already configured at app launch
        let audioSession = AVAudioSession.sharedInstance()
        do {
            if !audioSession.secondaryAudioShouldBeSilencedHint {
                try audioSession.setActive(true, options: [])
            }
        } catch {
            print("❌ Failed to activate audio session: \(error)")
            throw RecordingError.recordingFailed
        }
        
        // Post notification after audio session is verified
        NotificationCenter.default.post(name: NSNotification.Name("RecordingDidStart"), object: nil)
        
        // Create unique filename
        let filename = generateFilename()
        currentRecordingURL = getDocumentsDirectory().appendingPathComponent(filename)
        
        
        guard let url = currentRecordingURL else {
            throw RecordingError.fileCreationFailed
        }
        
        // Create and configure recorder
        audioRecorder = try AVAudioRecorder(url: url, settings: audioSettings)
        audioRecorder?.delegate = self
        audioRecorder?.isMeteringEnabled = true
        audioRecorder?.prepareToRecord()
        
        // Start recording
        let success = audioRecorder?.record() ?? false
        
        guard success else {
            throw RecordingError.recordingFailed
        }
        
        // Update state
        isRecording = true
        isPaused = false
        recordingDuration = 0
        pausedDuration = 0
        recordingStartTime = Date()
        hasRecording = false
        maxDurationReached = false
        
        // Start timer
        startTimer()
        
        print("🎙️ Recording started: \(filename)")
    }
    
    /// Pause the current recording
    func pauseRecording() {
        guard isRecording, !isPaused else { return }
        
        audioRecorder?.pause()
        isPaused = true
        pauseStartTime = Date()
        
        // Stop timer
        recordingTimer?.invalidate()
        recordingTimer = nil
        
        print("⏸️ Recording paused at \(formatTime(recordingDuration))")
    }
    
    /// Resume a paused recording
    func resumeRecording() {
        guard isRecording, isPaused else { return }
        
        // Calculate paused duration
        if let pauseStart = pauseStartTime {
            pausedDuration += Date().timeIntervalSince(pauseStart)
        }
        
        audioRecorder?.record()
        isPaused = false
        pauseStartTime = nil
        
        // Restart timer
        startTimer()
        
        print("▶️ Recording resumed")
    }
    
    /// Stop the current recording
    func stopRecording() {
        guard isRecording else { return }
        
        // Update UI state immediately
        isRecording = false
        isPaused = false
        hasRecording = true
        
        // Stop timer immediately
        recordingTimer?.invalidate()
        recordingTimer = nil
        
        print("⏹️ Recording stopping...")
        
        // Do cleanup on background thread
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            
            // Stop recorder
            self.audioRecorder?.stop()
            
            // Notify metronome
            DispatchQueue.main.async {
                NotificationCenter.default.post(
                    name: NSNotification.Name("RecordingDidStop"),
                    object: nil
                )
            }
            
            // Deactivate audio session
            try? AVAudioSession.sharedInstance().setActive(
                false,
                options: .notifyOthersOnDeactivation
            )
            
            print("⏹️ Recording stopped: \(self.formatTime(self.recordingDuration))")
            print("📁 Saved to: \(self.currentRecordingURL?.lastPathComponent ?? "unknown")")
        }
    }
    
    /// Delete the current recording
    func deleteRecording() {
        guard let url = currentRecordingURL else { return }
        
        do {
            try FileManager.default.removeItem(at: url)
            print("🗑️ Deleted recording: \(url.lastPathComponent)")
        } catch {
            print("❌ Failed to delete recording: \(error.localizedDescription)")
        }
        
        currentRecordingURL = nil
        hasRecording = false
        recordingDuration = 0
    }
    
    /// Save the recording with a new filename and return the URL
    func saveRecording(as filename: String) throws -> URL {
        guard let currentURL = currentRecordingURL else {
            throw RecordingError.noRecording
        }
        
        // Ensure filename has .m4a extension
        let finalFilename = filename.hasSuffix(".m4a") ? filename : "\(filename).m4a"
        
        // Create new URL with custom filename
        let newURL = getDocumentsDirectory().appendingPathComponent(finalFilename)
        
        // Move file to new location
        try FileManager.default.moveItem(at: currentURL, to: newURL)
        
        print("💾 Recording saved as: \(finalFilename)")
        
        // Reset state
        currentRecordingURL = nil
        hasRecording = false
        recordingDuration = 0
        
        return newURL
    }
    
    // MARK: - Timer Management
    
    private func startTimer() {
        recordingTimer = Timer.scheduledTimer(withTimeInterval: 0.1, repeats: true) { [weak self] _ in
            self?.updateDuration()
        }
    }
    
    private func updateDuration() {
        guard let startTime = recordingStartTime else { return }
        recordingDuration = Date().timeIntervalSince(startTime) - pausedDuration
        
        
        if recordingDuration >= MAX_RECORDING_DURATION {
            print("⏱️ Max recording duration (90 minutes) reached - auto-stopping")
            recordingDuration = MAX_RECORDING_DURATION
            stopRecording()
            maxDurationReached = true
        }
    }
    
    // MARK: - Audio Levels
    
    /// Get current recording audio level (0.0 to 1.0)
    func getAudioLevel() -> Float {
        guard let recorder = audioRecorder, recorder.isRecording else {
            return 0.0
        }
        
        recorder.updateMeters()
        let averagePower = recorder.averagePower(forChannel: 0)
        
        // Convert decibels to 0...1 range
        // -160 dB (silence) to 0 dB (max)
        let normalized = (averagePower + 160) / 160
        return max(0, min(1, normalized))
    }
    
    // MARK: - Helper Methods
    
    private func generateFilename() -> String {
        let timestamp = ISO8601DateFormatter().string(from: Date())
        // Remove colons and other special characters for filesystem compatibility
        let cleanTimestamp = timestamp.replacingOccurrences(of: ":", with: "-")
        return "recording_\(cleanTimestamp).m4a"
    }
    
    private func getDocumentsDirectory() -> URL {
        FileManager.default.urls(for: .documentDirectory, in: .userDomainMask)[0]
    }
    
    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%02d:%02d", minutes, seconds)
    }
}

// MARK: - AVAudioRecorderDelegate

extension AudioRecordingManager: AVAudioRecorderDelegate {
    func audioRecorderDidFinishRecording(_ recorder: AVAudioRecorder, successfully flag: Bool) {
        if flag {
            print("✅ Recording finished successfully")
        } else {
            print("❌ Recording failed")
            hasRecording = false
        }
    }
    
    func audioRecorderEncodeErrorDidOccur(_ recorder: AVAudioRecorder, error: Error?) {
        if let error = error {
            print("❌ Recording error: \(error.localizedDescription)")
        }
    }
}

// MARK: - Error Types

enum RecordingError: LocalizedError {
    case permissionDenied
    case fileCreationFailed
    case recordingFailed
    case noRecording
    
    var errorDescription: String? {
        switch self {
        case .permissionDenied:
            return "Microphone permission is required to record audio."
        case .fileCreationFailed:
            return "Failed to create recording file."
        case .recordingFailed:
            return "Failed to start recording."
        case .noRecording:
            return "No recording available to save."
        }
    }
}
