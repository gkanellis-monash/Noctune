//
//  MetronomeManager.swift
//  Noctune
//
//  Created by Georgia Kanellis on 6/11/2025.
//  Metronome engine using AVAudioEngine for sample-accurate timing
//

import Foundation
import AVFoundation
import UIKit

class MetronomeEngine: ObservableObject {
    
    static let shared = MetronomeEngine()

    
    // MARK: - Published Properties
    
    @Published var isPlaying = false
    @Published var currentBeat: Int = 0
    
    private var isRestarting = false
    private var isKeyboardVisible = false
    
    @Published var bpm: Int = 120 {
        didSet {
            if isPlaying {
                restart()
            }
        }
    }
    
    @Published var timeSignature: String = "4/4" {
        didSet {
            if isPlaying {
                restart()
            }
        }
    }
    
    @Published var subdivision: NoteSubdivision = .crotchet {
        didSet {
            if isPlaying {
                restart()
            }
        }
    }
    
    @objc private func keyboardWillShow() {
        isKeyboardVisible = true
    }

    @objc private func keyboardWillHide() {
        isKeyboardVisible = false
    }
    
    // MARK: - Private Audio Properties
    private var syncTimer: DispatchSourceTimer?
    private let audioQueue = DispatchQueue(label: "com.noctune.metronome.sync",
                                           qos: .userInteractive
                                            )
    private let stopGroup = DispatchGroup()
    private var shouldContinueScheduling = false
    
    private let engine = AVAudioEngine()
    private let playerNode = AVAudioPlayerNode()
    private let pitchShifter = AVAudioUnitTimePitch()
    
    /// The loaded metronome click sounds
    private var regularClickBuffer: AVAudioPCMBuffer?  // Normal pitch
    private var accentClickBuffer: AVAudioPCMBuffer?   // Higher pitch for beat 1
    
    /// Track whether we're currently recording (affects audio routing)
    private var isRecording = false
    
    /// How many beats ahead we schedule
    private let scheduleAheadCount = 10
    
    /// Track which beat we've scheduled up to
    private var nextBeatToSchedule: Int = 0
    
    /// Sample rate (usually 44,100 Hz)
    private var sampleRate: Double = 44100.0
    
    /// Store the audio engine's start time for sync calculations
    private var audioEngineStartTime: AVAudioTime?
    
    
    
    // MARK: - Time Signature Math
    
    private var beatsPerMeasure: Int {
        let components = timeSignature.split(separator: "/")
        return Int(components.first ?? "4") ?? 4
    }
    
    private var clicksPerBeat: Int {
        switch subdivision {
        case .crotchet: return 1
        case .quaver: return 2
        case .triplet: return 3
        case .semiquaver: return 4
        }
    }
    
    // MARK: - Initialization

    init() {
        setupAudioEngine()
        loadClickSound()
        
        // Pre-warm the engine on a background thread to eliminate first-start delay
        DispatchQueue.global(qos: .userInitiated).async { [weak self] in
            guard let self = self else { return }
            do {
                self.engine.prepare()
                try self.engine.start()
                Thread.sleep(forTimeInterval: 0.1)
                self.engine.stop()
                print("✅ Audio engine pre-warmed in init")
            } catch {
                print("⚠️ Failed to pre-warm engine: \(error)")
            }
        }
        
        // Listen for recording state changes
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(recordingDidStart),
            name: NSNotification.Name("RecordingDidStart"),
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(recordingDidStop),
            name: NSNotification.Name("RecordingDidStop"),
            object: nil
        )
        
        // Listen for keyboard to avoid lag
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillShow),
            name: UIResponder.keyboardWillShowNotification,
            object: nil
        )
        NotificationCenter.default.addObserver(
            self,
            selector: #selector(keyboardWillHide),
            name: UIResponder.keyboardWillHideNotification,
            object: nil
        )
    }
    
    // MARK: - Thread-Safe Property Updates
    /// Updates @Published properties on main thread synchronously (blocks until complete)
    private func updatePublishedPropertySync<T>(_ keyPath: ReferenceWritableKeyPath<MetronomeEngine, T>, to value: T) {
        if Thread.isMainThread {
            self[keyPath: keyPath] = value
        } else {
            DispatchQueue.main.sync {
                self[keyPath: keyPath] = value
            }
        }
    }

    /// Updates @Published properties on main thread asynchronously (non-blocking)
    private func updatePublishedPropertyAsync<T>(_ keyPath: ReferenceWritableKeyPath<MetronomeEngine, T>, to value: T) {
        if Thread.isMainThread {
            self[keyPath: keyPath] = value
        } else {
            DispatchQueue.main.async {
                self[keyPath: keyPath] = value
            }
        }
    }
    
    // MARK: - Audio Engine Setup (with Pitch Shifter)
    
    private func setupAudioEngine() {
        // Attach nodes
        engine.attach(playerNode)
        engine.attach(pitchShifter)
        
        // change pitch in real-time
        engine.connect(playerNode, to: pitchShifter, format: nil)
        engine.connect(pitchShifter, to: engine.mainMixerNode, format: nil)
        
        // Set default pitch (no shift)
        pitchShifter.pitch = 0
        
        sampleRate = engine.outputNode.outputFormat(forBus: 0).sampleRate
        
        print("🎵 Metronome engine initialized with pitch shifter (sample rate: \(sampleRate) Hz)")
    }
    
    // MARK: - Audio File Loading
    
    private func loadClickSound() {
        guard let fileURL = Bundle.main.url(forResource: "metronome_click", withExtension: "wav") else {
            print("❌ Metronome click sound not found in bundle")
            return
        }
        
        do {
            let audioFile = try AVAudioFile(forReading: fileURL)
            
            // Create regular buffer
            guard let buffer = AVAudioPCMBuffer(
                pcmFormat: audioFile.processingFormat,
                frameCapacity: AVAudioFrameCount(audioFile.length)
            ) else {
                print("❌ Failed to create audio buffer")
                return
            }
            
            try audioFile.read(into: buffer)
            regularClickBuffer = buffer
            
            // Create pitch-shifted buffer for accent
            accentClickBuffer = createPitchShiftedBuffer(from: buffer, pitchShift: 1.2)
            
            print("✅ Loaded metronome click: \(audioFile.length) samples @ \(audioFile.fileFormat.sampleRate) Hz")
            
        } catch {
            print("❌ Failed to load metronome click: \(error.localizedDescription)")
        }
    }

    // Helper function to create pitch-shifted buffer
    private func createPitchShiftedBuffer(from sourceBuffer: AVAudioPCMBuffer, pitchShift: Float) -> AVAudioPCMBuffer? {
        let format = sourceBuffer.format
        let sourceFrameCount = sourceBuffer.frameLength
        
        guard let newBuffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: sourceFrameCount) else {
            return nil
        }
        
        newBuffer.frameLength = sourceFrameCount
        
        // Simple resampling for pitch shift
        for channel in 0..<Int(format.channelCount) {
            guard let sourceData = sourceBuffer.floatChannelData?[channel],
                  let destData = newBuffer.floatChannelData?[channel] else {
                continue
            }
            
            for frame in 0..<Int(sourceFrameCount) {
                let sourceFrame = Float(frame) * pitchShift
                let sourceIndex = Int(sourceFrame)
                
                if sourceIndex < Int(sourceFrameCount) {
                    destData[frame] = sourceData[sourceIndex]
                }
            }
        }
        
        return newBuffer
    }
    // MARK: - Playback Controls
    
    func start() {
        guard !isPlaying else { return }
        guard regularClickBuffer != nil, accentClickBuffer != nil else {
            print("❌ Cannot start metronome - no click sounds loaded")
            return
        }
        
        // Dispatch ALL work to audio queue (including the wait)
        audioQueue.async { [weak self] in
            guard let self = self else { return }
            
            // Wait for any pending stop - but with proper timeout handling
            let result = self.stopGroup.wait(timeout: .now() + 2.0)
            
            if result == .timedOut {
                print("⚠️ Stop operation timed out - forcing start anyway")
            }
            
            // Now start (on audio queue)
            self.startInternal()
        }
    }

    private func startInternal() {
        updatePublishedPropertySync(\.isPlaying, to: true)
        updatePublishedPropertySync(\.currentBeat, to: 1)  // Start at beat 1
        
        // Check guard AFTER setting isPlaying
        guard isPlaying else {
            print("⚠️ startInternal guard failed - already playing")
            return
        }
        guard regularClickBuffer != nil, accentClickBuffer != nil else { return }
        
        // Non-published properties can be set directly
        shouldContinueScheduling = true
        nextBeatToSchedule = 0
        
        do {
            // Configure audio session BEFORE starting engine
            configureAudioSession()
            
            // Engine operations on audio queue
            engine.prepare()
            try engine.start()
            
            // Audio scheduling
            playerNode.stop()
            playerNode.reset()
            
            scheduleNextBeats()
            playerNode.play()
            
            // Start timer (on same queue)
            startSyncTimer()
            
            // Update timing on MAIN thread
            DispatchQueue.main.async {
                self.audioEngineStartTime = AVAudioTime(hostTime: mach_absolute_time())
            }
            
            print("▶️ Metronome started at \(self.bpm) BPM, \(self.timeSignature)")
            
        } catch {
            print("❌ Failed to start metronome engine: \(error.localizedDescription)")
            // Rollback state on failure
            updatePublishedPropertySync(\.isPlaying, to: false)
            shouldContinueScheduling = false
        }
    }
    

    func stop() {
        guard isPlaying else {
            print("⏹️ Stop called but not playing - ignoring")
            return
        }
        
        // Use SYNC for critical isPlaying state
        updatePublishedPropertySync(\.isPlaying, to: false)
        
        print("⏹️ Metronome stopping...")
        
        // ALL audio cleanup on serial audio queue
        audioQueue.async { [weak self] in
            guard let self = self else { return }
            
            // Enter group FIRST
            self.stopGroup.enter()
            
            // Ensure we always leave, even if something fails
            defer {
                print("⏹️ Stop cleanup complete - leaving stopGroup")
                self.stopGroup.leave()
            }
            
            // Stop scheduling new beats FIRST
            self.shouldContinueScheduling = false
            print("🛑 Beat scheduling disabled")
            
            // Stop the sync timer AND wait for it
            if let timer = self.syncTimer {
                timer.cancel()
                self.syncTimer = nil
                
                // Wait a full timer period to ensure no handlers are running
                Thread.sleep(forTimeInterval: 0.1)
                print("⏹️ Sync timer stopped and drained")
            }
            
            // Drain audio pipeline
            Thread.sleep(forTimeInterval: 0.15)
            print("⏹️ Audio pipeline drained")
            
            // Now stop audio nodes
            self.playerNode.stop()
            print("⏹️ PlayerNode stopped")
            
            self.engine.stop()
            print("⏹️ Engine stopped")
            
            // Reset remaining UI state - use ASYNC since not critical
            DispatchQueue.main.async {
                self.audioEngineStartTime = nil
                self.currentBeat = 0
                print("⏹️ UI state reset")
            }
        }
    }
    
    func toggle() {
        if isPlaying {
            stop()
        } else {
            start()
        }
    }
    
    private func restart() {
        // Prevent overlapping restarts
        guard !isRestarting else {
            print("⚠️ Restart already in progress - ignoring")
            return
        }
        
        let wasPlaying = isPlaying
        guard wasPlaying else { return }
        
        isRestarting = true
        print("🔄 Restart initiated...")
        
        stop()
        
        // Wait longer than stop()
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { [weak self] in
            guard let self = self else { return }
            
            self.start()
            self.isRestarting = false
            print("✅ Restart complete")
        }
    }
    
    // MARK: - Click Scheduling (with Pitch Control)
    
    private func scheduleNextBeats() {
        for _ in 0..<scheduleAheadCount {
            scheduleNextBeat()
        }
    }
    
    private func scheduleNextBeat() {
        guard shouldContinueScheduling else {
            print("🛑 Skipping beat schedule - metronome stopping")
            return  // early exit if stopping
        }
        
        let beatInterval = 60.0 / Double(bpm)
        let clickInterval = beatInterval / Double(clicksPerBeat)
        
        let clickTime = Double(nextBeatToSchedule) * clickInterval
        let sampleTime = AVAudioFramePosition(clickTime * sampleRate)
        
        let totalClicksPerMeasure = beatsPerMeasure * clicksPerBeat
        let clickInMeasure = nextBeatToSchedule % totalClicksPerMeasure
        let isAccent = (clickInMeasure == 0)
        
        guard let buffer = isAccent ? accentClickBuffer : regularClickBuffer else { return }

        // On background thread
        playerNode.scheduleBuffer(
            buffer,
            at: AVAudioTime(sampleTime: sampleTime, atRate: sampleRate),
            options: [],
            completionCallbackType: .dataPlayedBack
        ) { [weak self] _ in
            // on AVFoundation thread not audioQueue
            self?.scheduleNextBeat()
        }
        
        playerNode.volume = isAccent ? 1.0 : 0.7
        nextBeatToSchedule += 1
    }
    
    // MARK: - Sync Timer
    // Update UI to match audio reality (not timer reality)
    
    private func startSyncTimer() {
        syncTimer?.cancel()
        syncTimer = nil
        
        let timer = DispatchSource.makeTimerSource(queue: audioQueue)
        
        // Slower update when keyboard visible to reduce main thread contention
        let interval: TimeInterval = isKeyboardVisible ? 0.1 : 0.05
        timer.schedule(deadline: .now(), repeating: interval)
        
        timer.setEventHandler { [weak self] in
            self?.updateBeatFromAudioTimeline()
        }
        timer.resume()
        
        syncTimer = timer
        
        print("⏱️ Sync timer started on audio queue (interval: \(interval)s)")
    }
    
    private func updateBeatFromAudioTimeline() {
        // Runs on audioQueue every 0.05 seconds (20 times per second)
        
        // Early exit if we're stopping
        guard shouldContinueScheduling else {
            return
        }
        
        // Get current audio time from engine
        guard let nodeTime = playerNode.lastRenderTime,
              let playerTime = playerNode.playerTime(forNodeTime: nodeTime) else {
            return
        }
        
        // Calculate elapsed time in seconds based on audio samples
        let elapsedSamples = Double(playerTime.sampleTime)
        let elapsedSeconds = elapsedSamples / sampleRate
        
        // Calculate which beat we're on
        let beatInterval = 60.0 / Double(bpm)
        let clickInterval = beatInterval / Double(clicksPerBeat)
        
        let totalClicks = Int(elapsedSeconds / clickInterval)
        let totalClicksPerMeasure = beatsPerMeasure * clicksPerBeat
        let clickInMeasure = totalClicks % totalClicksPerMeasure
        
        // Only update on main beats (not subdivisions)
        if clickInMeasure % clicksPerBeat == 0 {
            let newBeat = (clickInMeasure / clicksPerBeat) % beatsPerMeasure + 1
            
            // Only update if beat actually changed
            if newBeat != currentBeat {
                // Use ASYNC for high-frequency updates - prevents blocking!
                updatePublishedPropertyAsync(\.currentBeat, to: newBeat)
            }
        }
    }
    
    // MARK: - Audio Session with Recording Coordination
    private func configureAudioSession() {
        let audioSession = AVAudioSession.sharedInstance()
        
        do {
            // Set correct category based on recording state
            if isRecording {
                // Recording active: use playAndRecord to allow metronome + recording
                try audioSession.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
                print("🔊 Audio session configured for recording + metronome (playAndRecord)")
            } else {
                // No recording: just playback
                try audioSession.setCategory(.playback, mode: .default)
                print("🔊 Audio session configured for metronome only (playback)")
            }
            
            // Activate session
            try audioSession.setActive(true, options: [])
            
        } catch {
            print("❌ Failed to configure audio session: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Recording State Observers
    
    @objc private func recordingDidStart() {
        print("🎤 Recording started - adjusting metronome routing")
        isRecording = true
        
        // Reconfigure audio to use earpiece
        if isPlaying {
            configureAudioSession()
        }
    }
    
    @objc private func recordingDidStop() {
        print("🎤 Recording stopped - restoring metronome routing")
        isRecording = false
        
        // If metronome is playing, just reconfigure audio (don't stop/start)
        if isPlaying {
            print("🔄 Reconfiguring metronome audio after recording")
            
            // Reconfigure audio session without stopping playback
            configureAudioSession()
            
            // Small delay then ensure engine is running
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                if !self.engine.isRunning {
                    // Only restart if engine actually stopped
                    do {
                        try self.engine.start()
                        self.playerNode.play()
                        print("✅ Metronome engine restarted")
                    } catch {
                        print("❌ Failed to restart engine: \(error)")
                    }
                }
            }
        }
    }
    
    // MARK: - Cleanup
    
    deinit {
        print("🧹 MetronomeEngine deinit called (isPlaying: \(isPlaying))")
        
        // Clean up audio on background thread (don't touch stopGroup)
        let playerNode = self.playerNode
        let engine = self.engine
        let syncTimer = self.syncTimer
        
        DispatchQueue.global(qos: .userInitiated).async {
            syncTimer?.cancel()
            playerNode.stop()
            engine.stop()
            print("🧹 MetronomeEngine audio cleaned up")
        }
        
        NotificationCenter.default.removeObserver(self)
        print("🧹 MetronomeEngine fully cleaned up")
    }
}
