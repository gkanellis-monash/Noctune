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
    
    // MARK: - Initialisation
    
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
    
    // MARK: - Tone Generation
    func startTone(frequency: Double) {
        currentFrequency = frequency
        
        Task {
            do {
                // Request tuning fork capability - coordinator handles combinations
                try await AudioCoordinator.shared.requestCapability(.tuningFork)
                
                await MainActor.run {
                    do {
                        if !self.audioEngine.isRunning {
                            try self.audioEngine.start()
                        }
                        
                        self.scheduleToneBuffer()
                        self.playerNode.play()
                        
                        self.updatePublishedProperty(\.isPlaying, to: true)
                        
                        print("🔊 Playing tone: \(self.currentFrequency) Hz")
                    } catch {
                        print("❌ Failed to start tone: \(error)")
                    }
                }
            } catch {
                print("❌ Failed to request tuning fork: \(error)")
            }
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
        
        Task {
            try? await AudioCoordinator.shared.releaseCapability(.tuningFork)
            print("🔇 Tone stopped")
        }
    }

    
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
