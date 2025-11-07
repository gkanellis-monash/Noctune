//
//  RecordView.swift
//  Noctune
//
//  Created by Georgia Kanellis on 17/9/2025.
//  Main recording interface with metronome and tuner
//

import SwiftUI
import AVFoundation

struct RecordView: View {
    var namespace: Namespace.ID
    let instrument: Instrument
    let preselectedPiece: MusicPiece?
    
    // Recording manager - handles all audio recording logic
    @StateObject private var recordingManager = AudioRecordingManager()
    
    @Environment(\.scenePhase) var scenePhase
    @EnvironmentObject var recordingContext: RecordingContext
    
    // Modal states
    @State private var showingMetronome = false
    @State private var showingTuner = false
    @State private var showingSaveSheet = false
    @State private var tunerMode: TunerMode = .radial
    
    @State private var showPermissionAlert = false
    @State private var showAutoPauseAlert = false
    @State private var showMaxDurationAlert = false
    
    @State private var recordingSaved = false

    
    // Metronome settings
    @State private var pulseScale: CGFloat = 1.0
    @ObservedObject private var metronome = MetronomeEngine.shared
    
    var body: some View {
        ZStack {
            WaveBackgroundStatic()
            
            VStack(spacing: 40) {
                Spacer()
                // MARK: - Top Controls (Metronome & Tuner)


                HStack {
                    ToolButton(
                        icon: "metronome",
                        label: "Metronome",
                        isActive: metronome.isPlaying
                    ) {
                        showingMetronome = true
                    }
                    
                    Spacer()
                    
                    ToolButton(
                        icon: "tuningfork",
                        label: "Tuner",
                        isActive: false
                    ) {
                        showingTuner = true
                    }
                }
                .padding(.horizontal, 40)
                                

                // MARK: - Record/Pause Button with Beat Indicators
                ZStack {
                    // Beat indicators (arc around top half of button)
                    if metronome.isPlaying {
                        ForEach(1...beatsPerMeasure, id: \.self) { beat in
                            BeatIndicator(
                                beatNumber: beat,
                                isActive: metronome.currentBeat == beat,
                                isAccent: beat == 1
                            )
                            .position(beatPosition(for: beat, total: beatsPerMeasure))
                        }
                    }
                    
                    Button(action: toggleRecording) {
                        ZStack {
                            Circle()
                                .fill(Color.noctuneButtonBackground)
                                .frame(width: 220, height: 220)
                                .shadow(color: Color.noctuneTitle.opacity(0.2), radius: 60, x: 0, y: 4)
                            
                            // Custom record button design
                            if !recordingManager.isRecording {
                                // Not recording
                                ZStack {
                                    // Outer ring
                                    Circle()
                                        .stroke(Color.noctuneAccent, lineWidth: 6)
                                        .frame(width: 100, height: 100)
                                    
                                    // Inner filled circle
                                    Circle()
                                        .fill(Color.noctuneAccent)
                                        .frame(width: 70, height: 70)
                                }
                                .scaleEffect(pulseScale)
                                .onAppear {
                                    withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                                        pulseScale = 1.05
                                    }
                                }
                            } else {
                                // Recording or paused - show icon
                                Image(systemName: recordButtonIcon)
                                    .font(.system(size: 100, weight: .bold))
                                    .foregroundColor(.noctuneAccent)
                            }
                        }
                    }
                    .buttonStyle(.plain)
                }
                .frame(height: 300)
                
                // MARK: - Recording Timer
                Text(formatTime(recordingManager.recordingDuration))
                    .font(.system(size: 48, weight: .light, design: .monospaced))
                    .foregroundColor(.noctuneTitle)
                
                Spacer()
                Spacer()
                Spacer()
                Spacer()

            }
            
            // MARK: - Floating Paused State Buttons (Overlay)
            if recordingManager.isRecording && recordingManager.isPaused {
                VStack(spacing: 0) {
                    Spacer()
                    
                    HStack(spacing: 16) {
                        // Discard Button
                        Button(action: discardRecording) {
                            HStack {
                                Image(systemName: "trash")
                                Text("Discard")
                            }
                            .fontWeight(.semibold)
                            .foregroundColor(.noctuneOnAccent)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.noctuneDanger)
                            .cornerRadius(25)
                            .shadow(color: Color.noctuneTitle.opacity(0.2), radius: 8, x: 0, y: 4)
                        }
                        
                        // Save Recording Button
                        Button(action: saveRecording) {
                            HStack {
                                Image(systemName: "checkmark.circle")
                                Text("Save")
                            }
                            .fontWeight(.semibold)
                            .foregroundColor(.noctuneOnAccent)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.noctuneAccent)
                            .cornerRadius(25)
                            .shadow(color: Color.noctuneOnLanding.opacity(0.2), radius: 8, x: 0, y: 4)
                        }
                    }
                    .padding(.horizontal, 40)
                    .padding(.bottom, 80)
                }
                .transition(.move(edge: .bottom).combined(with: .opacity))
                .zIndex(1)
            }
        }
        .navigationTitle("Record")
        .navigationBarTitleDisplayMode(.inline)
        .sheet(isPresented: $showingMetronome) {
            MetronomeModal(metronome: metronome)
        }
        .sheet(isPresented: $showingTuner) {
            TunerModal(selectedMode: $tunerMode)
        }
        .sheet(isPresented: $showingSaveSheet, onDismiss: {
            // Only clean up if recording was actually saved
            if recordingSaved {
                print("🧹 Recording was saved - cleaning up...")
                recordingManager.stopRecording()
                recordingManager.isRecording = false
                recordingManager.isPaused = false
                recordingManager.recordingDuration = 0
                recordingSaved = false  // Reset flag
            } else {
                print("📋 Save sheet cancelled - keeping recording paused")
            }
        }) {
            SaveRecordingSheet(
                instrument: instrument,
                recordingDuration: recordingManager.recordingDuration,
                preselectedPiece: preselectedPiece,
                onSaveSuccess: {
                    recordingSaved = true
                },
                recordingManager: recordingManager
            )
        }
        .alert("Microphone Access Required", isPresented: $showPermissionAlert) {
            Button("Open Settings") {
                openAppSettings()
            }
            Button("Cancel", role: .cancel) { }
        } message: {
            Text("Noctune needs microphone access to record your practice sessions. Please enable it in Settings.")
        }
        .alert("Recording Paused", isPresented: $showAutoPauseAlert) {
            Button("Resume Recording") {
                resumeRecording()
            }
            Button("Keep Paused", role: .cancel) {
                // Alert will dismiss, recording stays paused
            }
        } message: {
            Text("Your recording was automatically paused when you left the app.")
        }
        .alert("Maximum Length Reached", isPresented: $showMaxDurationAlert) {
            Button("Save Recording") {
                saveRecording()
            }
            Button("Discard", role: .destructive) {
                discardRecording()
            }
        } message: {
            Text("Your recording has reached the maximum length of 90 minutes and has been stopped.")
        }
    
        // Keep screen on while in RecordView
        .onAppear {
            resetAudioSession()
            recordingManager.checkPermissions()
            print("📱 RecordView appeared - disabling screen auto-lock")
            UIApplication.shared.isIdleTimerDisabled = true
            
            // clear preselection after it's been used
            // This ensures it's nil next time unless explicitly set again
            if preselectedPiece != nil {
                print("🎯 Using preselected piece, will clear after save sheet")
            }
            

        }
        
        .onDisappear {
            // Re-enable screen auto-lock when leaving
            print("📱 RecordView disappeared - re-enabling screen auto-lock")
            UIApplication.shared.isIdleTimerDisabled = false
            
            // Turn off metronome
            if metronome.isPlaying {
                metronome.stop()
            }
            
            // Reset tuner mode for next session
            tunerMode = .radial
            
            // clear preselection when leaving RecordView
            recordingContext.clearPreselection()
            print("🧹 Cleared preselection")
        }
        
        // Auto-pause when app goes to background
        .onChange(of: scenePhase) { oldPhase, newPhase in
            handleScenePhaseChange(from: oldPhase, to: newPhase)
        }
        .onChange(of: recordingManager.maxDurationReached) { _, reached in
            if reached {
                showMaxDurationAlert = true
                recordingManager.maxDurationReached = false
            }
        }
        .onReceive(NotificationCenter.default.publisher(for: UIApplication.willEnterForegroundNotification)) { _ in
            print("🔄 App returned from background, re-checking permissions...")
            recordingManager.checkPermissions()
        }
        .onChange(of: recordingManager.isRecording) { oldValue, newValue in
            // When returning to not-recording state, restart pulse
            if !newValue {
                pulseScale = 1.0
                withAnimation(.easeInOut(duration: 1.5).repeatForever(autoreverses: true)) {
                    pulseScale = 1.05
                }
            }
        }
    }
    
    // MARK: - Computed Properties

    /// Number of beats per measure based on time signature
    private var beatsPerMeasure: Int {
        let components = metronome.timeSignature.split(separator: "/")
        return Int(components.first ?? "4") ?? 4
    }

    /// Calculate position for beat indicator in arc around button
    private func beatPosition(for beat: Int, total: Int) -> CGPoint {
        let buttonRadius: CGFloat = 110
        let gapFromButton: CGFloat = 40
        let indicatorRadius: CGFloat = buttonRadius + gapFromButton
        
        // Spacing constraints (in degrees)
        let minSpacing: CGFloat = 20
        let maxSpacing: CGFloat = 40
        
        // Calculate ideal spacing
        let idealSpacing = 180.0 / CGFloat(total + 1)
        
        // Clamp to min/max
        let actualSpacing = min(max(idealSpacing, minSpacing), maxSpacing)
        
        // Calculate actual arc range based on clamped spacing
        let actualArcRange = actualSpacing * CGFloat(total + 1)
        
        // Center the arc at top
        let arcCenter: CGFloat = -90
        let arcStart = arcCenter - (actualArcRange / 2)
        
        // Calculate angle for this beat
        let angle = arcStart + actualSpacing * CGFloat(beat)
        
        // Convert to radians
        let radians = angle * .pi / 180
        
        // Calculate position
        let x = cos(radians) * indicatorRadius
        let y = sin(radians) * indicatorRadius
        
        // Center point
        let centerX = UIScreen.main.bounds.width / 2
        return CGPoint(x: centerX + x, y: 150 + y)
    }
        
    /// Determines which icon to show on the record button based on recording state
    private var recordButtonIcon: String {
        if !recordingManager.isRecording {
            return "circle.fill"  // Record button (show as a dot to start recording)
        } else if recordingManager.isPaused {
            return "play.fill"    // Resume button (show play icon when paused)
        } else {
            return "pause.fill"   // Pause button (show pause icon when actively recording)
        }
    }
    
    // MARK: - Actions
    
    private func toggleRecording() {
        if !recordingManager.isRecording {
            startRecording()
        } else if recordingManager.isPaused {
            resumeRecording()
        } else {
            pauseRecording()
        }
    }
    
    private func startRecording() {
        print("🎤 Starting recording...")
        
        if !recordingManager.permissionGranted {
            showPermissionAlert = true
            return
        }
        
        do {
            try recordingManager.startRecording()
        } catch RecordingError.permissionDenied {
            showPermissionAlert = true
        } catch {
            print("❌ Failed to start recording: \(error.localizedDescription)")
        }
    }

    private func pauseRecording() {
        print("⏸️ Pausing recording...")
        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
            recordingManager.pauseRecording()
        }
    }

    private func resumeRecording() {
        print("▶️ Resuming recording...")
        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
            recordingManager.resumeRecording()
        }
    }
    
    private func discardRecording() {
        print("🗑️ Discarding recording...")
        withAnimation(.spring(response: 0.35, dampingFraction: 0.7)) {
            recordingManager.deleteRecording()
            recordingManager.isRecording = false
            recordingManager.isPaused = false
            recordingManager.recordingDuration = 0
        }
    }
    
    private func saveRecording() {
        print("💾 Showing save sheet (recording still paused)...")
        // Don't stop recording yet - keep it paused so user can cancel
        showingSaveSheet = true
    }
    
    /// Auto-pause recording when user leaves the app
    private func handleScenePhaseChange(from oldPhase: ScenePhase, to newPhase: ScenePhase) {
        // Only care if we're currently recording
        guard recordingManager.isRecording else { return }
        
        switch newPhase {
        case .background:
            // User left the app (home button, app switcher, etc.)
            if !recordingManager.isPaused {
                print("📱 App went to background while recording - auto-pausing")
                recordingManager.pauseRecording()
                showAutoPauseAlert = true
            }
            
        case .active:
            // User returned to the app
            print("📱 App became active - recording paused: \(recordingManager.isPaused)")
            
            if showAutoPauseAlert {
                print("📱 Showing auto-pause alert")
            }
            
        case .inactive:
            // Transitional state (Control Center, notifications, etc.)
            print("📱 App became inactive (transitional) - not pausing")
            
        @unknown default:
            break
        }
    }
    
    // MARK: - Helper Methods
    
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
    
    private func formatTime(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        let milliseconds = Int((time.truncatingRemainder(dividingBy: 1)) * 10)
        return String(format: "%02d:%02d.%01d", minutes, seconds, milliseconds)
    }
    
    private func resetAudioSession() {
        Task {
            do {
                let session = AVAudioSession.sharedInstance()
                try session.setActive(false)
                try await Task.sleep(nanoseconds: 100_000_000) // 0.1s delay
                try session.setCategory(.playAndRecord, mode: .default, options: [.defaultToSpeaker, .allowBluetoothHFP])
                try session.setActive(true)
                print("✅ Audio session reset for recording")
            } catch {
                print("❌ Failed to reset audio session: \(error)")
            }
        }
    }
}

// MARK: - Tool Button Component

struct ToolButton: View {
    let icon: String
    let label: String
    let isActive: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            VStack(spacing: 8) {
                ZStack {
                    Circle()
                        .fill(isActive ? Color.noctuneAccent : Color.noctuneSurface)
                        .frame(width: 60, height: 60)
                    
                    Image(systemName: icon)
                        .font(.system(size: 24))
                        .foregroundColor(isActive ? .noctuneOnAccent : .noctuneOnSurface)
                }
                
                Text(label)
                    .font(.caption)
                    .foregroundColor(.noctuneOnSurface.opacity(0.7))
            }
        }
        .buttonStyle(.plain)
    }
}
    
// MARK: - Beat Indicator Positioning

struct BeatIndicator: View {
    let beatNumber: Int
    let isActive: Bool
    let isAccent: Bool
    
    var body: some View {
        ZStack {
            // Background circle
            Circle()
                .fill(isActive ? Color.noctuneAccent : Color.noctuneSurface)
                .frame(width: 40, height: 40)
            
            // Outer glow when active
            if isActive {
                Circle()
                    .fill(Color.noctuneAccent.opacity(0.3))
                    .frame(width: 50, height: 50)
                    .blur(radius: 8)
            }
            
            // Beat number
            Text("\(beatNumber)")
                .font(.system(size: 18, weight: isAccent ? .bold : .semibold, design: .rounded))
                .foregroundColor(isActive ? .noctuneOnAccent : .noctuneOnSurface.opacity(0.6))
        }
        .scaleEffect(isActive ? 1.1 : 1.0)
        .animation(.spring(response: 0.2, dampingFraction: 0.6), value: isActive)
    }
}

