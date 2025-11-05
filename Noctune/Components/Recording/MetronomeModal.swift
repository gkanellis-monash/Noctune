//
//  MetronomeModal.swift
//  Noctune
//
//  Created by Georgia Kanellis on 30/10/2025.
//  Modal for metronome settings and controls
//

import SwiftUI

struct MetronomeModal: View {
    @Environment(\.dismiss) var dismiss
    
    // ✅ Receive the metronome engine (not bindings)
    // This allows us to control it directly
    @ObservedObject var metronome: MetronomeEngine
    
    var body: some View {
        ZStack {
            Color.noctunePrimaryBackground.ignoresSafeArea()
            
            VStack(spacing: 30) {
                // MARK: - Header
                HStack {
                    Spacer()
                    
                    Text("Metronome")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.noctuneOnSurface)
                    
                    Spacer()
                    
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.title3)
                            .foregroundColor(.noctuneOnSurface.opacity(0.6))
                    }
                }
                .padding(.horizontal)
                .padding(.top)
                
                Spacer()
                
                // MARK: - BPM Control
                VStack(spacing: 16) {
                    HStack(spacing: 20) {
                        Button {
                            if metronome.bpm > 40 {
                                metronome.bpm -= 1
                            }
                        } label: {
                            Image(systemName: "minus.circle.fill")
                                .font(.system(size: 44))
                                .foregroundColor(.noctuneAccent)
                        }
                        
                        VStack(spacing: 4) {
                            Text("\(metronome.bpm)")
                                .font(.system(size: 72, weight: .bold, design: .rounded))
                                .foregroundColor(.noctuneAccent)
                            
                            Text("BPM")
                                .font(.subheadline)
                                .foregroundColor(.noctuneOnSurface.opacity(0.6))
                        }
                        
                        Button {
                            if metronome.bpm < 300 {
                                metronome.bpm += 1
                            }
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 44))
                                .foregroundColor(.noctuneAccent)
                        }
                    }
                    
                    // BPM Slider
                    Slider(value: Binding(
                        get: { Double(metronome.bpm) },
                        set: { metronome.bpm = Int($0) }
                    ), in: 40...300, step: 1)
                        .tint(.noctuneAccent)
                        .padding(.horizontal, 40)
                }
                
                Divider()
                    .padding(.horizontal)
                
                // MARK: - Time Signature
                VStack(spacing: 12) {
                    Text("Time Signature")
                        .font(.headline)
                        .foregroundColor(.noctuneOnSurface)
                    
                    HStack(spacing: 16) {
                        ForEach(["2/4", "3/4", "4/4", "6/8"], id: \.self) { sig in
                            TimeSignatureButton(
                                signature: sig,
                                isSelected: metronome.timeSignature == sig
                            ) {
                                metronome.timeSignature = sig
                            }
                        }
                    }
                }
                
                Divider()
                    .padding(.horizontal)
                
                // MARK: - Note Subdivision
                VStack(spacing: 12) {
                    Text("Beat Subdivision")
                        .font(.headline)
                        .foregroundColor(.noctuneOnSurface)
                    
                    HStack(spacing: 16) {
                        ForEach(NoteSubdivision.allCases, id: \.self) { subdivision in
                            SubdivisionButton(
                                subdivision: subdivision,
                                isSelected: metronome.subdivision == subdivision
                            ) {
                                metronome.subdivision = subdivision
                            }
                        }
                    }
                }
                
                // MARK: - 🎵 Beat Indicator (Visual Feedback)
                //
                // THEORY: Visual beat indicator helps users see the rhythm
                // - Shows which beat in the measure is currently playing
                // - Beat 1 (accent) is highlighted differently
                // - Updates in real-time as metronome plays
                //
                // Only visible when metronome is playing
                
                if metronome.isPlaying {
                    VStack(spacing: 12) {
                        Text("Current Beat")
                            .font(.caption)
                            .foregroundColor(.noctuneOnSurface.opacity(0.6))
                        
                        HStack(spacing: 12) {
                            ForEach(1...beatsPerMeasure, id: \.self) { beat in
                                BeatIndicator(
                                    beatNumber: beat,
                                    isActive: metronome.currentBeat == beat,
                                    isAccent: beat == 1
                                )
                            }
                        }
                    }
                    .padding(.top, 10)
                    .transition(.opacity.combined(with: .scale))
                }
                
                Spacer()
                
                // MARK: - Start/Stop Button
                // ✅ Replaces old "Done" button
                // Controls metronome playback directly
                
                Button {
                    metronome.toggle()
                } label: {
                    HStack(spacing: 12) {
                        Image(systemName: metronome.isPlaying ? "stop.fill" : "play.fill")
                            .font(.title3)
                        
                        Text(metronome.isPlaying ? "Stop Metronome" : "Start Metronome")
                            .fontWeight(.semibold)
                    }
                    .foregroundColor(.noctuneOnAccent)
                    .frame(maxWidth: .infinity)
                    .padding()
                    .background(metronome.isPlaying ? Color.red.opacity(0.8) : Color.noctuneAccent)
                    .cornerRadius(25)
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 40)
            }
        }
        // ✅ Allow adjustments while playing
        // No need to stop metronome when modal dismisses
    }
    
    // MARK: - Helper: Parse Time Signature
    
    /// Extracts beats per measure from time signature string
    /// Example: "4/4" → 4, "3/4" → 3, "6/8" → 6
    private var beatsPerMeasure: Int {
        let components = metronome.timeSignature.split(separator: "/")
        return Int(components.first ?? "4") ?? 4
    }
}

// MARK: - Supporting Types

enum NoteSubdivision: String, CaseIterable {
    case quarter = "♩"
    case eighth = "♪"
    case triplet = "♪♪♪"
    case sixteenth = "♬"
}

// MARK: - Time Signature Button

struct TimeSignatureButton: View {
    let signature: String
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(signature)
                .font(.title3)
                .fontWeight(.semibold)
                .foregroundColor(isSelected ? .noctuneOnAccent : .noctuneOnSurface)
                .frame(width: 70, height: 70)
                .background(isSelected ? Color.noctuneAccent : Color.noctuneSurface)
                .cornerRadius(12)
        }
    }
}

// MARK: - Subdivision Button

struct SubdivisionButton: View {
    let subdivision: NoteSubdivision
    let isSelected: Bool
    let action: () -> Void
    
    var body: some View {
        Button(action: action) {
            Text(subdivision.rawValue)
                .font(.title2)
                .foregroundColor(isSelected ? .noctuneOnAccent : .noctuneOnSurface)
                .frame(width: 70, height: 70)
                .background(isSelected ? Color.noctuneAccent : Color.noctuneSurface)
                .cornerRadius(12)
        }
    }
}

// MARK: - 🎨 Beat Indicator Component
//
// Visual indicator for current beat in the measure
// - Pulses when active
// - Accent (beat 1) shown differently
// - Matches app's glassmorphism aesthetic

struct BeatIndicator: View {
    let beatNumber: Int
    let isActive: Bool
    let isAccent: Bool
    
    var body: some View {
        ZStack {
            // Background circle
            Circle()
                .fill(isActive ? Color.noctuneAccent : Color.noctuneSurface)
                .frame(width: 50, height: 50)
            
            // Outer glow when active
            if isActive {
                Circle()
                    .fill(Color.noctuneAccent.opacity(0.3))
                    .frame(width: 60, height: 60)
                    .blur(radius: 8)
            }
            
            // Beat number
            Text("\(beatNumber)")
                .font(.system(size: 20, weight: isAccent ? .bold : .semibold, design: .rounded))
                .foregroundColor(isActive ? .noctuneOnAccent : .noctuneOnSurface.opacity(0.6))
        }
        .scaleEffect(isActive ? 1.1 : 1.0)
        .animation(.spring(response: 0.2, dampingFraction: 0.6), value: isActive)
    }
}

// MARK: - Preview

struct MetronomeModal_Previews: PreviewProvider {
    static var previews: some View {
        MetronomeModal(metronome: MetronomeEngine())
    }
}
