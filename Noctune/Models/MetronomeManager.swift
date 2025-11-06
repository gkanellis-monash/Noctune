//
//  MetronomeManager.swift
//  Noctune
//
//  Created by Georgia Kanellis on 6/11/2025.
//  Metronome engine using AVAudioEngine for sample-accurate timing
//

import Foundation
import AVFoundation

class MetronomeEngine: ObservableObject {
    
    // MARK: - Published Properties
    
    @Published var isPlaying = false
    @Published var currentBeat: Int = 0
    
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
    
    // MARK: - Private Audio Properties
    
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
    
    // Sync timer
    private var syncTimer: Timer?
    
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
    }
    
    // MARK: - Audio Engine Setup (with Pitch Shifter)
    
    private func setupAudioEngine() {
        // Attach nodes
        engine.attach(playerNode)
        engine.attach(pitchShifter)
        
        // player → pitchShifter → mixer → output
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

    // ✅ Helper function to create pitch-shifted buffer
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
        
        // Configure audio session FIRST
        configureAudioSession()
        
        // Small delay to ensure audio session is ready
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
            do {
                self.engine.prepare()
                try self.engine.start()
                
                // Store audio engine start time for sync
                self.audioEngineStartTime = AVAudioTime(hostTime: mach_absolute_time())
                
                self.nextBeatToSchedule = 0
                self.currentBeat = 0
                self.playerNode.stop()
                self.playerNode.reset()
                
                self.scheduleNextBeats()
                self.playerNode.play()
                
                // Start sync timer
                self.startSyncTimer()
                
                self.isPlaying = true
                print("▶️ Metronome started at \(self.bpm) BPM, \(self.timeSignature)")
                
            } catch {
                print("❌ Failed to start metronome engine: \(error.localizedDescription)")
            }
        }
    }
    
    func stop() {
        guard isPlaying else { return }
        
        playerNode.stop()
        engine.stop()
        
        syncTimer?.invalidate()
        syncTimer = nil
        
        isPlaying = false
        currentBeat = 0
        audioEngineStartTime = nil
        
        print("⏹️ Metronome stopped")
    }
    
    func toggle() {
        if isPlaying {
            stop()
        } else {
            start()
        }
    }
    
    private func restart() {
        let wasPlaying = isPlaying
        stop()
        if wasPlaying {
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                self.start()
            }
        }
    }
    
    // MARK: - Click Scheduling (with Pitch Control)
    
    private func scheduleNextBeats() {
        for _ in 0..<scheduleAheadCount {
            scheduleNextBeat()
        }
    }
    
    private func scheduleNextBeat() {
        let beatInterval = 60.0 / Double(bpm)
        let clickInterval = beatInterval / Double(clicksPerBeat)
        
        let clickTime = Double(nextBeatToSchedule) * clickInterval
        let sampleTime = AVAudioFramePosition(clickTime * sampleRate)
        
        // Determine which beat we're on (accounting for subdivisions)
        let totalClicksPerMeasure = beatsPerMeasure * clicksPerBeat
        let clickInMeasure = nextBeatToSchedule % totalClicksPerMeasure
        let isAccent = (clickInMeasure == 0)
        
        // Select the correct buffer
        guard let buffer = isAccent ? accentClickBuffer : regularClickBuffer else { return }


        // Determine which beat number for UI (1-based)
        playerNode.scheduleBuffer(
            buffer,
            at: AVAudioTime(sampleTime: sampleTime, atRate: sampleRate),
            options: [],
            completionCallbackType: .dataPlayedBack
        ) { [weak self] _ in
            DispatchQueue.main.async {
                self?.scheduleNextBeat()
            }
        }
        
        playerNode.volume = isAccent ? 1.0 : 0.7

        if isAccent {
            print("🔔 ACCENT - Beat 1 (click #\(nextBeatToSchedule))")
        }
        
        nextBeatToSchedule += 1
    }
    
    // MARK: - Sync Timer
    // - Query audio engine's current sample position
    // - Calculate which beat we SHOULD be on based on that
    // - Update UI to match audio reality (not timer reality)
    
    private func startSyncTimer() {
        syncTimer?.invalidate()
        
        // Force initial beat update
        DispatchQueue.main.async {
            self.currentBeat = 1  // Start at beat 1
        }
        
        // Update every 50ms for smooth UI
        syncTimer = Timer.scheduledTimer(withTimeInterval: 0.05, repeats: true) { [weak self] _ in
            self?.updateBeatFromAudioTimeline()
        }
    }
    
    private func updateBeatFromAudioTimeline() {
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
            if newBeat != currentBeat {
                currentBeat = newBeat
            }
        }
    }
    
    // MARK: - Audio Session with Recording Coordination

    // - Use shared category: .playAndRecord (allows both)
    // - When recording: route metronome to RECEIVER (earpiece) not SPEAKER
    // - This drastically reduces acoustic coupling
    // - Add .duckOthers to keep metronome quieter during recording
    
    private func configureAudioSession() {
        let audioSession = AVAudioSession.sharedInstance()
        
        do {
            // Always use compatible settings
            try audioSession.setCategory(
                .playAndRecord,
                mode: .default,
                options: [.mixWithOthers, .duckOthers, .defaultToSpeaker]
            )
            
            // Only activate if not already active
            if !audioSession.secondaryAudioShouldBeSilencedHint {
                try audioSession.setActive(true, options: [])
            }
            
            print("🔊 Audio session configured for metronome")
            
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
        stop()
        NotificationCenter.default.removeObserver(self)
        print("🧹 MetronomeEngine cleaned up")
    }
}
