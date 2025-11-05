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
    
    // MARK: - Published Properties (UI observes these)
    
    @Published var isPlaying = false
    @Published var currentBeat: Int = 0
    
    /// Current BPM
    @Published var bpm: Int = 120 {
        didSet {
            if isPlaying {
                // If BPM changes while playing, restart with new tempo
                restart()
            }
        }
    }
    
    /// Time signature
    @Published var timeSignature: String = "4/4" {
        didSet {
            if isPlaying {
                restart()
            }
        }
    }
    
    /// Subdivision
    @Published var subdivision: NoteSubdivision = .quarter {
        didSet {
            if isPlaying {
                restart()
            }
        }
    }
    
    // MARK: - Private Audio Properties
    
    /// The audio engine - core of our timing system
    private let engine = AVAudioEngine()
    
    /// Player node - plays our click samples
    private let playerNode = AVAudioPlayerNode()
    
    /// The loaded metronome click sound
    private var clickBuffer: AVAudioPCMBuffer?
    
    /// Timer for updating UI beat indicator
    /// Note: This is NOT for audio timing! Just for visual feedback
    /// Audio timing is handled by AVAudioEngine's sample-accurate scheduling
    private var beatUpdateTimer: Timer?
    
    /// How many beats ahead we schedule (buffer for smooth playback)
    private let scheduleAheadCount = 10
    
    /// Track which beat we've scheduled up to
    private var nextBeatToSchedule: Int = 0
    
    /// Sample rate (usually 44,100 Hz = 44,100 samples per second)
    private var sampleRate: Double = 44100.0
    
    // MARK: - 🧮 THEORY: Time Signature Math
    //
    // Time signature = "beatsPerMeasure/noteValue"
    // Example: "4/4" means 4 quarter notes per measure
    //          "6/8" means 6 eighth notes per measure
    //
    // We parse this to know:
    // 1. How many beats before we repeat (beatsPerMeasure)
    // 2. Beat 1 is always the "accent" (stronger click)
    
    /// Number of beats per measure (e.g., 4 in "4/4", 3 in "3/4")
    private var beatsPerMeasure: Int {
        let components = timeSignature.split(separator: "/")
        return Int(components.first ?? "4") ?? 4
    }

    /// How many clicks per beat based on subdivision
    private var clicksPerBeat: Int {
        switch subdivision {
        case .quarter: return 1
        case .eighth: return 2
        case .triplet: return 3
        case .sixteenth: return 4
        }
    }
    
    // MARK: - Initialization
    
    init() {
        setupAudioEngine()
        loadClickSound()
    }
    
    // MARK: - Audio Engine Setup
    
    private func setupAudioEngine() {
        // Attach player node to engine
        engine.attach(playerNode)
        
        // Connect player → mixer → output (standard audio graph)
        engine.connect(playerNode, to: engine.mainMixerNode, format: nil)
        
        // Get sample rate from output (usually 44,100 Hz)
        sampleRate = engine.outputNode.outputFormat(forBus: 0).sampleRate
        
        print("🎵 Metronome engine initialized (sample rate: \(sampleRate) Hz)")
    }
    
    // MARK: - Audio File Loading
    
    private func loadClickSound() {
        // TODO: Replace "metronome_click" with your actual filename
        guard let fileURL = Bundle.main.url(forResource: "metronome_click", withExtension: "wav") else {
            print("❌ Metronome click sound not found in bundle")
            return
        }
        
        do {
            // Load the audio file
            let audioFile = try AVAudioFile(forReading: fileURL)
            
            // Create a buffer to hold the audio data
            guard let buffer = AVAudioPCMBuffer(
                pcmFormat: audioFile.processingFormat,
                frameCapacity: AVAudioFrameCount(audioFile.length)
            ) else {
                print("❌ Failed to create audio buffer")
                return
            }
            
            // Read the file into the buffer
            try audioFile.read(into: buffer)
            clickBuffer = buffer
            
            print("✅ Loaded metronome click: \(audioFile.length) samples @ \(audioFile.fileFormat.sampleRate) Hz")
            
        } catch {
            print("❌ Failed to load metronome click: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Playback Controls
    
    /// Start the metronome
    func start() {
        guard !isPlaying else { return }
        guard clickBuffer != nil else {
            print("❌ Cannot start metronome - no click sound loaded")
            return
        }
        
        // Configure audio session for playback only (won't interfere with recording)
        configureAudioSession()
        
        do {
            // Prepare and start the engine
            engine.prepare()
            try engine.start()
            
            // Reset beat counter
            nextBeatToSchedule = 0
            currentBeat = 0
            
            // Schedule initial batch of clicks
            scheduleNextBeats()
            
            // Start player
            playerNode.play()
            
            // Start UI update timer
            startBeatUpdateTimer()
            
            isPlaying = true
            print("▶️ Metronome started at \(bpm) BPM, \(timeSignature)")
            
        } catch {
            print("❌ Failed to start metronome engine: \(error.localizedDescription)")
        }
    }
    
    /// Stop the metronome
    func stop() {
        guard isPlaying else { return }
        
        // Stop player and engine
        playerNode.stop()
        engine.stop()
        
        // Stop UI timer
        beatUpdateTimer?.invalidate()
        beatUpdateTimer = nil
        
        isPlaying = false
        currentBeat = 0
        
        print("⏹️ Metronome stopped")
    }
    
    /// Toggle metronome on/off
    func toggle() {
        if isPlaying {
            stop()
        } else {
            start()
        }
    }
    
    /// Restart with current settings (used when BPM/time sig changes)
    private func restart() {
        let wasPlaying = isPlaying
        stop()
        if wasPlaying {
            start()
        }
    }
    
    // MARK: - Click Schedulin
    
    private func scheduleNextBeats() {
        guard let buffer = clickBuffer else { return }
        
        // Schedule the next batch of clicks
        for _ in 0..<scheduleAheadCount {
            scheduleNextBeat(buffer: buffer)
        }
    }
    
    private func scheduleNextBeat(buffer: AVAudioPCMBuffer) {
        // Calculate time for this beat
        let beatInterval = 60.0 / Double(bpm) // Seconds per beat
        let clickInterval = beatInterval / Double(clicksPerBeat) // Seconds per click
        
        // Current click time in seconds
        let clickTime = Double(nextBeatToSchedule) * clickInterval
        
        // Convert to sample time (sample-accurate scheduling!)
        let sampleTime = AVAudioFramePosition(clickTime * sampleRate)
        
        // Determine if this is an accent beat (beat 1 of the measure)
        // We need to account for subdivisions
        let totalClicksPerMeasure = beatsPerMeasure * clicksPerBeat
        let clickInMeasure = nextBeatToSchedule % totalClicksPerMeasure
        let isAccent = clickInMeasure == 0
        
        // Determine which beat number for UI (1-based)
        // For subdivisions, only update UI on main beats
        let beatNumber = (nextBeatToSchedule / clicksPerBeat) % beatsPerMeasure + 1
        
        // Schedule the buffer at this exact sample time
        playerNode.scheduleBuffer(
            buffer,
            at: AVAudioTime(sampleTime: sampleTime, atRate: sampleRate),
            options: [],
            completionCallbackType: .dataPlayedBack
        ) { [weak self] _ in
            // This callback fires when the click actually plays
            // Schedule one more click to maintain our buffer
            DispatchQueue.main.async {
                self?.scheduleNextBeat(buffer: buffer)
            }
        }
        
        // Adjust volume for accent vs regular beats
        // Accent (beat 1) is louder
        if isAccent {
            playerNode.volume = 1.0 // Full volume for accent
        } else {
            playerNode.volume = 0.7 // Quieter for other beats
        }
        
        nextBeatToSchedule += 1
    }
    
    // MARK: - UI Beat Update Timer
    
    private func startBeatUpdateTimer() {
        let beatInterval = 60.0 / Double(bpm)
        let updateInterval = beatInterval / Double(clicksPerBeat)
        
        // Start time for calculating beat positions
        let startTime = Date()
        
        beatUpdateTimer = Timer.scheduledTimer(withTimeInterval: updateInterval, repeats: true) { [weak self] _ in
            guard let self = self else { return }
            
            // Calculate which beat we should be on based on elapsed time
            let elapsed = Date().timeIntervalSince(startTime)
            let totalClicks = Int(elapsed / updateInterval)
            let clickInMeasure = totalClicks % (self.beatsPerMeasure * self.clicksPerBeat)
            
            // Only update on main beats, not subdivisions
            if clickInMeasure % self.clicksPerBeat == 0 {
                self.currentBeat = (clickInMeasure / self.clicksPerBeat) % self.beatsPerMeasure + 1
            }
        }
    }
    
    // MARK: - Audio Session Configuration
    //
    // Configure session so metronome doesn't interfere with recording
    //
    // .playAndRecord mode allows:
    // - Metronome plays through speakers
    // - Microphone records separately
    // - Metronome audio is NOT captured by microphone (hardware isolation)
    //
    // .mixWithOthers option allows:
    // - Metronome + recording can happen simultaneously
    // - Won't interrupt other audio apps
    
    private func configureAudioSession() {
        let audioSession = AVAudioSession.sharedInstance()
        
        do {
            // Use playAndRecord so we can play metronome while recording
            // defaultToSpeaker ensures clicks play through speaker, not earpiece
            try audioSession.setCategory(
                .playAndRecord,
                mode: .default,
                options: [.defaultToSpeaker, .mixWithOthers]
            )
            try audioSession.setActive(true)
            
            print("🔊 Audio session configured for metronome + recording")
            
        } catch {
            print("❌ Failed to configure audio session: \(error.localizedDescription)")
        }
    }
    
    // MARK: - Cleanup
    
    deinit {
        stop()
        print("🧹 MetronomeEngine cleaned up")
    }
}
