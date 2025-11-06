//
//  TunerModal.swift
//  Noctune
//
//  Created by Georgia Kanellis on 31/10/2025.
//  Modal coordinator for tuner functionality
//

import SwiftUI
import AVFoundation

struct TunerModal: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject private var tuner = TunerEngine.shared
    @ObservedObject private var metronome = MetronomeEngine.shared
    @ObservedObject private var toneGenerator = TuningForkManager.shared
    
    // rack if recording is active
    @State private var isRecordingActive: Bool = false
    
    @State private var selectedMode: TunerMode = .radial
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.noctunePrimaryBackground.ignoresSafeArea()
                
                VStack(spacing: 20) {
                    // MARK: - Mode Selector
                    SegmentedControl(
                        options: TunerMode.allCases,
                        selection: $selectedMode
                    )
                    .padding(.horizontal)
                    .padding(.top, 10)
                    
                    Spacer()
                    
                    // MARK: - Mode Content
                    if selectedMode == .radial {
                        TunerDialView(tuner: tuner)
                    } else {
                        TuningForkView(toneGenerator: toneGenerator)
                    }
                    
                    Spacer()
                }
            }
            .navigationTitle("Tuner")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(.noctuneOnSurface)
                            .padding(8)
                    }
                }
            }
            .toolbarBackground(.hidden, for: .navigationBar)
        }
        .onAppear {
            // Check if recording is active
            let audioSession = AVAudioSession.sharedInstance()
            isRecordingActive = (audioSession.category == .playAndRecord)
            
            if isRecordingActive {
                print("🎤 Tuner opened during active recording")
            }
            
            // Stop metronome to avoid audio session conflicts
            if metronome.isPlaying {
                print("🎵 Auto-stopping metronome for tuner")
                metronome.stop()
            }
            
            // Start appropriate audio mode
            if selectedMode == .radial {
                tuner.startListening()
            }
        }
        .onDisappear {
            // Clean up audio
            tuner.stopListening()
            toneGenerator.stopTone()
            
            // Only cleanup if NOT recording
            if !isRecordingActive {
                cleanupAudioSession()
            } else {
                // restore the recording session
                do {
                    let audioSession = AVAudioSession.sharedInstance()
                    try audioSession.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker])
                    try audioSession.setActive(true)
                    print("🎤 Restored recording session after tuner close")
                } catch {
                    print("❌ Failed to restore recording session: \(error)")
                }
            }
        }
        .onChange(of: selectedMode) { oldValue, newValue in
            handleModeChange(from: oldValue, to: newValue)
        }
    }
    
    // MARK: - Mode Management
    
    private func handleModeChange(from oldMode: TunerMode, to newMode: TunerMode) {
        if newMode == .radial {
            toneGenerator.stopTone()
            tuner.startListening()
        } else {
            tuner.stopListening()
        }
    }
    
    // MARK: - Audio Session Cleanup
    
    private func cleanupAudioSession() {
        do {
            let audioSession = AVAudioSession.sharedInstance()
            try audioSession.setActive(false, options: .notifyOthersOnDeactivation)
            print("🧹 Tuner audio session cleaned up")
        } catch {
            print("⚠️ Failed to cleanup audio session: \(error)")
        }
    }
}
