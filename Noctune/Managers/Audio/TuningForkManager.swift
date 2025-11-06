//
//  TuningForkManager.swift
//  Noctune
//
//  Created by Georgia Kanellis on 7/11/2025.
//  Manages sine wave tone generation for tuning fork
//

import AVFoundation

class TuningForkManager: ObservableObject {
    
    // MARK: - Singleton
    static let shared = TuningForkManager()
    
    // MARK: - Published Properties
    @Published private(set) var isPlaying: Bool = false
    
    // MARK: - Audio Components
    private let audioEngine = AVAudioEngine()
    private let playerNode = AVAudioPlayerNode()
    private var currentFrequency: Double = 440.0
    
    // MARK: - Audio Format
    private let sampleRate: Double = 44100.0
    
    // MARK: - Initialization
    
    private init() {
        setupAudioEngine()
    }
    
    // MARK: - Audio Engine Setup
    
    private func setupAudioEngine() {
        audioEngine.attach(playerNode)
        
        let format = AVAudioFormat(
            standardFormatWithSampleRate: sampleRate,
            channels: 1
        )!
        
        audioEngine.connect(
            playerNode,
            to: audioEngine.mainMixerNode,
            format: format
        )
        
        audioEngine.prepare()
        
        print("✅ TuningForkManager: Audio engine configured")
    }
    
    // MARK: - Public Interface
    
    func startTone(frequency: Double) {
        currentFrequency = frequency
        
        do {
            let audioSession = AVAudioSession.sharedInstance()
            
            // Check if recording is active
            let currentCategory = audioSession.category
            
            if currentCategory == .playAndRecord {
                // Recording is active - don't change category, just activate
                print("🎤 Recording active - using existing .playAndRecord session")
                try audioSession.setActive(true)
            } else {
                // No recording - safe to set .playback
                try audioSession.setCategory(.playback, mode: .default)
                try audioSession.setActive(true)
                print("🔊 Set audio session to .playback for tuning fork")
            }
            
            if !audioEngine.isRunning {
                try audioEngine.start()
            }
            
            scheduleToneBuffer()
            playerNode.play()
            
            updatePublishedProperty(\.isPlaying, to: true)
            
            print("🔊 Playing tone: \(frequency) Hz")
            
        } catch {
            print("❌ Failed to start tone: \(error.localizedDescription)")
        }
    }
    
    func updateTone(frequency: Double) {
        guard isPlaying else { return }
        
        currentFrequency = frequency
        
        playerNode.stop()
        scheduleToneBuffer()
        playerNode.play()
        
        print("🔄 Updated tone: \(frequency) Hz")
    }
    
    func stopTone() {
        guard isPlaying else { return }
        
        playerNode.stop()
        audioEngine.stop()
        
        updatePublishedProperty(\.isPlaying, to: false)
        
        // Only deactivate if we're not recording
        do {
            let audioSession = AVAudioSession.sharedInstance()
            
            // Check if recording is still active
            if audioSession.category == .playAndRecord {
                // Recording is active - don't deactivate, just log
                print("🔇 Tone stopped (keeping recording session active)")
            } else {
                // No recording - safe to deactivate
                try audioSession.setActive(false, options: .notifyOthersOnDeactivation)
                print("🔇 Tone stopped and audio session cleaned up")
            }
        } catch {
            print("⚠️ Failed to cleanup audio session: \(error)")
        }
    }
    
    // MARK: - Tone Generation
    
    private func scheduleToneBuffer() {
        let buffer = generateSineWave(frequency: currentFrequency)
        playerNode.scheduleBuffer(buffer, at: nil, options: .loops) { }
    }
    
    private func generateSineWave(frequency: Double) -> AVAudioPCMBuffer {
        // Generate 0.5 seconds of complete waveform cycles
        let desiredDuration = 0.5
        let cyclesNeeded = ceil(frequency * desiredDuration)
        let framesPerCycle = sampleRate / frequency
        let frameCount = AVAudioFrameCount(cyclesNeeded * framesPerCycle)
        
        let format = AVAudioFormat(
            standardFormatWithSampleRate: sampleRate,
            channels: 1
        )!
        
        let buffer = AVAudioPCMBuffer(pcmFormat: format, frameCapacity: frameCount)!
        buffer.frameLength = frameCount
        
        guard let channelData = buffer.floatChannelData else { return buffer }
        let samples = channelData[0]
        
        let angularFrequency = 2.0 * .pi * frequency
        let amplitude: Float = 0.25
        
        for frame in 0..<Int(frameCount) {
            let time = Double(frame) / sampleRate
            let sample = Float(sin(angularFrequency * time)) * amplitude
            samples[frame] = sample
        }
        
        return buffer
    }
    
    // MARK: - Thread-Safe Property Updates
    
    private func updatePublishedProperty<T>(_ keyPath: ReferenceWritableKeyPath<TuningForkManager, T>, to value: T) {
        if Thread.isMainThread {
            self[keyPath: keyPath] = value
        } else {
            DispatchQueue.main.async {
                self[keyPath: keyPath] = value
            }
        }
    }
}
