//
//  TunerManager.swift
//  Noctune
//
//  Created by Georgia Kanellis on 2/11/2025.
//


import AVFoundation
import Accelerate

class TunerEngine: ObservableObject {
    
    // MARK: - Singleton
    static let shared = TunerEngine()
    
    // MARK: - Published Properties
    
    @Published private(set) var isListening: Bool = false
    @Published private(set) var detectedFrequency: Double = 0.0
    @Published private(set) var detectedNote: String = "A"
    @Published private(set) var detectedOctave: Int = 4
    @Published private(set) var cents: Double = 0.0
    
    @Published private(set) var permissionGranted: Bool = false
    
    private var frequencyHistory: [Double] = []
    private let smoothingFrames = 3  // Average over 3 frames
    
    // MARK: - Audio Engine Components
    
    private let audioEngine = AVAudioEngine()
    private let bufferSize: AVAudioFrameCount = 4096  // ~93ms at 44.1kHz
    
    // MARK: - FFT Configuration
    
    private var fftSetup: FFTSetup?
    private let log2n = vDSP_Length(12)  // 2^12 = 4096 samples
    
    // MARK: - Initialisation
    
    private init() {
        // Singleton pattern - private init
        setupFFT()
    }
    
    deinit {
        // Clean up FFT resources
        if let setup = fftSetup {
            vDSP_destroy_fftsetup(setup)
        }
    }
    
    // MARK: - Permission Checking

    /// Check microphone permission status
    func checkPermissions() {
        if #available(iOS 17.0, *) {
            // iOS 17+ uses AVAudioApplication
            switch AVAudioApplication.shared.recordPermission {
            case .granted:
                updatePublishedProperty(\.permissionGranted, to: true)
                print("🎤 TunerEngine: Microphone permission granted")
                
            case .denied:
                updatePublishedProperty(\.permissionGranted, to: false)
                print("❌ TunerEngine: Microphone permission denied")
                
            case .undetermined:
                print("❓ TunerEngine: Microphone permission not yet requested")
                AVAudioApplication.requestRecordPermission { [weak self] granted in
                    DispatchQueue.main.async {
                        self?.permissionGranted = granted
                        print(granted ? "✅ TunerEngine: Permission granted" : "❌ TunerEngine: Permission denied")
                    }
                }
                
            @unknown default:
                updatePublishedProperty(\.permissionGranted, to: false)
                print("⚠️ TunerEngine: Unknown permission status")
            }
        } else {
            // Fallback for iOS 16 and earlier
            switch AVAudioSession.sharedInstance().recordPermission {
            case .granted:
                updatePublishedProperty(\.permissionGranted, to: true)
                print("🎤 TunerEngine: Microphone permission granted")
                
            case .denied:
                updatePublishedProperty(\.permissionGranted, to: false)
                print("❌ TunerEngine: Microphone permission denied")
                
            case .undetermined:
                print("❓ TunerEngine: Microphone permission not yet requested")
                AVAudioSession.sharedInstance().requestRecordPermission { [weak self] granted in
                    DispatchQueue.main.async {
                        self?.permissionGranted = granted
                        print(granted ? "✅ TunerEngine: Permission granted" : "❌ TunerEngine: Permission denied")
                    }
                }
                
            @unknown default:
                updatePublishedProperty(\.permissionGranted, to: false)
                print("⚠️ TunerEngine: Unknown permission status")
            }
        }
    }
    
    // MARK: - Public Interface
    
    /// Start listening to microphone and detecting pitch
    func startListening() {
        guard !isListening else { return }
        
        // Prevent double-start
        guard !isListening else {
            print("⚠️ TunerEngine: Already listening, ignoring start request")
            return
        }
        
        Task {
            do {
                // Request tuner capability - coordinator handles combinations
                try await AudioCoordinator.shared.requestCapability(.tuner)
                
                // Remove any existing tap before installing new one
                await MainActor.run {
                    self.removeTapIfNeeded()
                    self.installAudioTap()
                    
                    do {
                        try self.audioEngine.start()
                        self.updatePublishedProperty(\.isListening, to: true)
                        print("🎤 TunerEngine: Started listening")
                    } catch {
                        print("❌ TunerEngine: Failed to start engine - \(error)")
                    }
                }
            } catch {
                print("❌ TunerEngine: Failed to configure session - \(error)")
            }
        }
    }

    /// Stop listening and release microphone
    func stopListening() {
        guard isListening else { return }
        
        // First update state to prevent re-entry
        updatePublishedProperty(\.isListening, to: false)
        
        // Then clean up audio
        removeTapIfNeeded()
        
        // Stop engine and wait for it to fully release resources
        if audioEngine.isRunning {
            audioEngine.stop()
            
            // Give engine time to stop and release mic
            Thread.sleep(forTimeInterval: 0.1)
        }
        
        Task {
            try? await AudioCoordinator.shared.releaseCapability(.tuner)
            print("🎤 TunerEngine: Stopped listening and released capability")
        }
    }

    // MARK: - Tap Management

    // Safely remove tap if it exists
    private func removeTapIfNeeded() {
        let inputNode = audioEngine.inputNode
        
        // Check if tap exists by trying to remove it (won't crash if none exists)
        inputNode.removeTap(onBus: 0)
        
        print("🧹 Removed audio tap (if it existed)")
    }
    
    // MARK: - Audio Tap Installation
    
    private func installAudioTap() {
        let inputNode = audioEngine.inputNode
        let inputFormat = inputNode.outputFormat(forBus: 0)
        
        print("🎤 Input format: \(inputFormat.sampleRate) Hz, \(inputFormat.channelCount) channels")
        
        // Install tap on the input node (microphone)
        inputNode.installTap(
            onBus: 0,
            bufferSize: bufferSize,
            format: inputFormat
        ) { [weak self] buffer, time in
            // on audio thread
            guard let self = self else { return }
            
            // Immediately move to background thread for processing
            DispatchQueue.global(qos: .userInitiated).async {
                self.processAudioBuffer(buffer, sampleRate: inputFormat.sampleRate)
            }
        }
    }
    
    // MARK: - Audio Processing
    
    private func processAudioBuffer(_ buffer: AVAudioPCMBuffer, sampleRate: Double) {
        guard let channelData = buffer.floatChannelData else { return }
        
        let frames = Int(buffer.frameLength)
        let samples = Array(UnsafeBufferPointer(start: channelData[0], count: frames))
        
        // Perform FFT
        let spectrum = performFFT(on: samples)
        
        // Find the dominant frequency
        let rawFrequency = findPeakFrequency(in: spectrum, sampleRate: sampleRate)
        
        // Only process if we detected a reasonable frequency
        guard rawFrequency > 60 && rawFrequency < 2000 else {
            return
        }
        
        // Apply smoothing
        let smoothedFrequency = smoothFrequency(rawFrequency)
        
        // Convert frequency to musical note
        let (note, octave, cents) = frequencyToNote(smoothedFrequency)
        
        // Update UI on main thread
        updatePublishedProperties(
            frequency: smoothedFrequency,
            note: note,
            octave: octave,
            cents: cents
        )
    }
    
    // MARK: - Smoothing
    
    private func smoothFrequency(_ newFrequency: Double) -> Double {
        // Add new frequency to history
        frequencyHistory.append(newFrequency)
        
        // Keep only recent history
        if frequencyHistory.count > smoothingFrames {
            frequencyHistory.removeFirst()
        }
        
        // Return average of recent frequencies
        let sum = frequencyHistory.reduce(0, +)
        return sum / Double(frequencyHistory.count)
    }
    
    // MARK: - FFT Setup
    
    private func setupFFT() {
        // Create FFT setup for 4096-point FFT
        fftSetup = vDSP_create_fftsetup(log2n, FFTRadix(kFFTRadix2))
        
        if fftSetup != nil {
            print("✅ FFT setup created successfully")
        } else {
            print("❌ Failed to create FFT setup")
        }
    }
    
    // MARK: - FFT Implementation

    private func performFFT(on samples: [Float]) -> [Float] {
        guard let fftSetup = fftSetup else {
            print("❌ FFT setup not initialized")
            return []
        }

        let n = Int(bufferSize)
        let halfN = n / 2

        // Ensure exactly n samples
        var processedSamples = samples
        if samples.count < n {
            processedSamples += Array(repeating: 0.0, count: n - samples.count)
        } else if samples.count > n {
            processedSamples = Array(samples.prefix(n))
        }

        // Window to reduce leakage
        let windowedSamples = applyHannWindow(to: processedSamples)

        // Prepare split-complex storage
        var realParts = [Float](repeating: 0, count: halfN)
        var imagParts = [Float](repeating: 0, count: halfN)

        // De-interleave: even → real, odd → imag (required by zrip)
        for i in 0..<halfN {
            realParts[i] = windowedSamples[i * 2]
            imagParts[i] = windowedSamples[i * 2 + 1]
        }

        // Magnitude output
        var magnitudes = [Float](repeating: 0, count: halfN)

        realParts.withUnsafeMutableBufferPointer { realPtr in
            imagParts.withUnsafeMutableBufferPointer { imagPtr in
                var split = DSPSplitComplex(realp: realPtr.baseAddress!,
                                            imagp: imagPtr.baseAddress!)

                // In-place real FFT
                vDSP_fft_zrip(fftSetup,
                              &split,
                              1,
                              log2n,
                              FFTDirection(FFT_FORWARD))

                // |X|
                magnitudes.withUnsafeMutableBufferPointer { magPtr in
                    vDSP_zvabs(&split,
                               1,
                               magPtr.baseAddress!,
                               1,
                               vDSP_Length(halfN))
                }
            }
        }

        // Normalize magnitudes
        var scale = Float(2.0 / Float(n))
        magnitudes.withUnsafeMutableBufferPointer { magPtr in
            vDSP_vsmul(magPtr.baseAddress!,
                       1,
                       &scale,
                       magPtr.baseAddress!,
                       1,
                       vDSP_Length(halfN))
        }

        return magnitudes
    }

    // MARK: - Windowing Function

    private func applyHannWindow(to samples: [Float]) -> [Float] {
        let n = samples.count
        var windowedSamples = [Float](repeating: 0, count: n)
        
        for i in 0..<n {
            // Hann window formula: 0.5 * (1 - cos(2π * i / (n-1)))
            let multiplier = 0.5 * (1.0 - cos(2.0 * .pi * Float(i) / Float(n - 1)))
            windowedSamples[i] = samples[i] * multiplier
        }
        
        return windowedSamples
    }
    
    // MARK: - Peak Detection

    private func findPeakFrequency(in spectrum: [Float], sampleRate: Double) -> Double {
        guard spectrum.count > 0 else { return 0.0 }
        
        let halfN = spectrum.count
        
        // STEP 1: Find the bin with maximum magnitude
        var maxMagnitude: Float = 0.0
        var maxIndex: vDSP_Length = 0
        vDSP_maxvi(spectrum, 1, &maxMagnitude, &maxIndex, vDSP_Length(halfN))
        
        // STEP 2: Ignore very quiet signals (noise floor)
        let noiseFloor: Float = 0.01
        guard maxMagnitude > noiseFloor else {
            return 0.0  // Too quiet - probably silence
        }
        
        // STEP 3: Apply parabolic interpolation for sub-bin accuracy
        let refinedIndex = parabolicInterpolation(
            spectrum: spectrum,
            peakIndex: Int(maxIndex)
        )
        
        // STEP 4: Convert bin index to frequency
        // Frequency = (bin_index * sample_rate) / FFT_size
        let frequency = Double(refinedIndex) * sampleRate / Double(bufferSize)
        
        return frequency
    }

    // MARK: - Parabolic Interpolation (Sub-bin accuracy)

    private func parabolicInterpolation(spectrum: [Float], peakIndex: Int) -> Float {
        // Need neighbors to interpolate
        guard peakIndex > 0 && peakIndex < spectrum.count - 1 else {
            return Float(peakIndex)
        }
        
        let alpha = spectrum[peakIndex - 1]  // Left neighbor
        let beta = spectrum[peakIndex]       // Peak
        let gamma = spectrum[peakIndex + 1]  // Right neighbor
        
        // Parabolic interpolation formula
        let offset = 0.5 * (alpha - gamma) / (alpha - 2 * beta + gamma)
        
        return Float(peakIndex) + offset
    }
    
    // MARK: - Frequency to Note Conversion
    
    private func frequencyToNote(_ frequency: Double) -> (note: String, octave: Int, cents: Double) {
        // Reference: A4 = 440 Hz = MIDI note 69
        let a4 = 440.0
        
        // Calculate semitones from A4
        let semitonesFromA4 = 12 * log2(frequency / a4)
        
        // Round to nearest semitone to get the note
        let nearestSemitone = round(semitonesFromA4)
        
        // Calculate cents deviation (-50 to +50)
        let centsDeviation = (semitonesFromA4 - nearestSemitone) * 100.0
        
        // Convert semitones to MIDI note number
        let midiNote = 69 + Int(nearestSemitone)  // A4 = 69
        
        // Extract note name and octave
        let noteName = noteNameFromMIDI(midiNote)
        let octave = (midiNote / 12) - 1
        
        return (noteName, octave, centsDeviation)
    }
    
    // MARK: - Note Name Helper
    
    private func noteNameFromMIDI(_ midiNote: Int) -> String {
        let noteNames = ["C", "C#", "D", "D#", "E", "F", "F#", "G", "G#", "A", "A#", "B"]
        let noteIndex = midiNote % 12
        return noteNames[noteIndex]
    }
    
    // MARK: - Thread-Safe Property Updates
    
    private func updatePublishedProperty<T>(_ keyPath: ReferenceWritableKeyPath<TunerEngine, T>, to value: T) {
        DispatchQueue.main.async {
            self[keyPath: keyPath] = value
        }
    }
    
    private func updatePublishedProperties(frequency: Double, note: String, octave: Int, cents: Double) {
        DispatchQueue.main.async {
            self.detectedFrequency = frequency
            self.detectedNote = note
            self.detectedOctave = octave
            self.cents = cents
        }
    }
}
