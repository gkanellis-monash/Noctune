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
    
    @State private var showPermissionAlert = false
    
    @Binding var selectedMode: TunerMode
    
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
                        .transition(.opacity.combined(with: .scale(scale: 0.95)))
                    } else {
                        TuningForkView(toneGenerator: toneGenerator)
                        .transition(.opacity.combined(with: .scale(scale: 0.95)))
                    }
                    
                    Spacer()
                }
                .animation(.smooth(duration: 0.3), value: selectedMode)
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
        .alert("Microphone Access Required", isPresented: $showPermissionAlert) {
            Button("Open Settings") {
                openAppSettings()
            }
            Button("Use Tuning Fork", role: .cancel) {
                withAnimation(.smooth(duration: 0.3)) {
                    selectedMode = .tuningFork
                }
            }

        } message: {
            Text("The chromatic tuner needs microphone access to detect pitch. Enable it in Settings, or use the tuning fork mode instead.")
        }
        .onChange(of: tuner.permissionGranted) { oldValue, newValue in
            // Only react if we're currently in radial mode
            guard selectedMode == .radial else {
                print("📻 Not in radial mode, ignoring permission check")
                return
            }
            
            if newValue {
                // Permission granted - start tuner
                if !tuner.isListening {
                    tuner.startListening()
                    print("🎤 Tuner started (permission granted)")
                }
            } else {
                // Permission not granted - show alert
                showPermissionAlert = true
                print("⚠️ No mic permission - showing alert")
            }
        }
        .onAppear {
            // Stop metronome to avoid audio session conflicts
            if metronome.isPlaying {
                print("🎵 Auto-stopping metronome for tuner")
                metronome.stop()
            }
            
            // Check permissions
            tuner.checkPermissions()
            
            // Give permission check time to complete, then check status if in radial mode
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                if selectedMode == .radial {
                    startTunerIfPermitted()
                }
            }
        }
        .onDisappear {
            // Clean up audio
            tuner.stopListening()
            toneGenerator.stopTone()
        }
        .onChange(of: selectedMode) { oldValue, newValue in
            handleModeChange(from: oldValue, to: newValue)
        }
    }
    
    
    // MARK: - Mode Management
    
    private func handleModeChange(from oldMode: TunerMode, to newMode: TunerMode) {
        if newMode == .radial {
            toneGenerator.stopTone()
            startTunerIfPermitted()
            
        } else {
            tuner.stopListening()
        }
    }
    
    // MARK: - Helper: Start Tuner With Permission Check
    
    private func startTunerIfPermitted() {
        if tuner.permissionGranted {
            tuner.startListening()
        } else {
            // Permission not granted - show alert
            showPermissionAlert = true
        }
    }
    
    // MARK: - Deep Link to Settings
    
    private func openAppSettings() {
        guard let settingsURL = URL(string: UIApplication.openSettingsURLString) else {
            print("❌ Failed to create Settings URL")
            return
        }
        
        UIApplication.shared.open(settingsURL) { success in
            if success {
                print("✅ Opened Settings app via deep link")
            } else {
                print("❌ Failed to open Settings app")
            }
        }
    }
    
}

