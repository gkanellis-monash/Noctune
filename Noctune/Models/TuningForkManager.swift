//
//  ToneGenerator.swift
//  Noctune
//
//  Generates pure sine wave tones for tuning fork mode
//

import AVFoundation

class ToneGenerator {
    
    // MARK: - Singleton
    static let shared = ToneGenerator()
    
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
        
        print("✅ ToneGenerator: Audio engine configured")
    }
    
    // MARK: - Public Interface
    
    func startTone(frequency: Double) {
        currentFrequency = frequency
        
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setCategory(.playback, mode: .default)
            try audioSession.setActive(true)
            
            if !audioEngine.isRunning {
                try audioEngine.start()
            }
            
            scheduleToneBuffer()
            playerNode.play()
            
            print("🔊 Playing tone: \(frequency) Hz")
            
        } catch {
            print("❌ Failed to start tone: \(error.localizedDescription)")
        }
    }
    
    func updateTone(frequency: Double) {
        currentFrequency = frequency
        
        playerNode.stop()
        scheduleToneBuffer()
        playerNode.play()
        
        print("🔄 Updated tone: \(frequency) Hz")
    }
    
    func stopTone() {
        playerNode.stop()
        audioEngine.stop()
        
        print("🔇 Tone stopped")
    }
    
    // MARK: - Tone Generation
    
    private func scheduleToneBuffer() {
        let buffer = generateSineWave(frequency: currentFrequency)
        playerNode.scheduleBuffer(buffer, at: nil, options: .loops) { }
    }
    
    private func generateSineWave(frequency: Double) -> AVAudioPCMBuffer {
        // ⭐ Use longer buffer - aim for ~0.5 seconds of complete cycles
        let desiredDuration = 0.5  // Half a second
        let cyclesNeeded = ceil(frequency * desiredDuration)  // Round up to complete cycles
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
}
