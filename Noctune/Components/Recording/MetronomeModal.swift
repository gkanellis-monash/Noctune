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
    
    @ObservedObject var metronome: MetronomeEngine
    @State private var selectedSubdivision: NoteSubdivision = .crotchet
    
    @State private var selectedNumerator: Int = 4
    @State private var selectedDenominator: Int = 4
    
    private func updateTimeSignature() {
        let newSignature = "\(selectedNumerator)/\(selectedDenominator)"
        
        // Only update if it actually changed
        if metronome.timeSignature != newSignature {
            metronome.timeSignature = newSignature
            
            // restart it to apply new time signature
            if metronome.isPlaying {
                metronome.stop()
                // Small delay to ensure clean restart
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                    metronome.start()
                }
            }
        }
    }

    var body: some View {
        ZStack {
            Color.noctunePrimaryBackground.ignoresSafeArea()
            
            VStack(spacing: 20) {
                // MARK: - Header
                HStack {
                    Spacer()
                    
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .font(.title3)
                            .foregroundColor(.noctuneOnSurface)
                            .padding(8)
                    }
                }
                .padding(.horizontal)
                .padding(.top)
                
                // MARK: - BPM Control
                VStack(spacing: 16) {
                    HStack(spacing: 20) {
                        // Minus button
                        Button {
                            if metronome.bpm > 40 {
                                metronome.bpm -= 1
                            }
                        } label: {
                            Image(systemName: "minus.circle.fill")
                                .font(.system(size: 40))
                                .foregroundColor(.noctuneOnLanding)
                        }
                        .frame(height: 80)
                        
                        // BPM field
                        VStack(spacing: 4) {
                            Text("\(metronome.bpm)")
                                .font(.system(size: 60, weight: .light, design: .monospaced))
                                .foregroundColor(.noctuneTitle)
                                .frame(width: 150)
                            
                            Text("BPM")
                                .font(.subheadline)
                                .foregroundColor(.noctuneOnSurface.opacity(0.6))
                        }
                        
                        // Plus button
                        Button {
                            if metronome.bpm < 300 {
                                metronome.bpm += 1
                            }
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 40))
                                .foregroundColor(.noctuneOnLanding)
                        }
                        .frame(height: 80)
                    }
                    
                    // BPM Slider
                    Slider(value: Binding(
                        get: { Double(metronome.bpm) },
                        set: { metronome.bpm = Int($0) }
                    ), in: 40...300, step: 1)
                        .tint(.noctuneAccent)
                        .padding(.horizontal, 40)
                }

                // MARK: - Time Signature
                VStack(spacing: 16) {
                    Text("Time Signature")
                        .font(.headline)
                        .foregroundColor(.noctuneOnSurface)
                    
                    HStack(spacing: 20) {
                        // Numerator picker
                        VStack(spacing: 8) {
                            Text("Beats")
                                .font(.caption)
                                .foregroundColor(.noctuneOnSurface.opacity(0.6))
                            
                            ScrollWheelPicker(
                                items: TimeSignature.validNumerators,
                                selection: $selectedNumerator
                            )
                        }
                        
                        // Divider slash
                        Text("/")
                            .font(.system(size: 48, weight: .light))
                            .foregroundColor(.noctuneOnSurface.opacity(0.4))
                            .padding(.top, 20)
                        
                        // Denominator picker
                        VStack(spacing: 8) {
                            Text("Note Value")
                                .font(.caption)
                                .foregroundColor(.noctuneOnSurface.opacity(0.6))
                            
                            ScrollWheelPicker(
                                items: TimeSignature.validDenominators,
                                selection: $selectedDenominator
                            )
                        }
                    }
                }
                .onChange(of: selectedNumerator) { _, _ in
                    updateTimeSignature()
                }
                .onChange(of: selectedDenominator) { _, _ in
                    updateTimeSignature()
                }
                
                // MARK: - Note Subdivision
                VStack(spacing: 12) {
                    Text("Beat Subdivision")
                        .font(.headline)
                        .foregroundColor(.noctuneOnSurface)
                    
                    SegmentedControl(
                        options: NoteSubdivision.allCases,
                        selection: $selectedSubdivision
                    )
                    .padding(.horizontal)
                }
                .onChange(of: selectedSubdivision) { _, newValue in
                    metronome.subdivision = newValue
                }

                Spacer()
                
                
                // MARK: - Start/Stop Button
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
                    .background(metronome.isPlaying ? Color.noctuneDanger : Color.noctuneAccent)
                    .cornerRadius(25)
                    .shadow(color: Color.noctuneOnLanding.opacity(0.2), radius: 8, x: 0, y: 4)
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 40)
                
                Spacer()
            }
        }
        .onAppear {
            // sync all state on appear
            let wasPlaying = metronome.isPlaying

            selectedSubdivision = metronome.subdivision
            
            if let timeSignature = TimeSignature(from: metronome.timeSignature) {
                selectedNumerator = timeSignature.beatsPerMeasure
                selectedDenominator = timeSignature.noteValue
            } else {
                // Fallback if parsing fails
                selectedNumerator = 4
                selectedDenominator = 4
            }
            if !wasPlaying {
                 updateTimeSignature()
             }
        }
    }
    
    
    // MARK: - Helpers:
    
    // Parse Time Signature
    private var beatsPerMeasure: Int {
        let components = metronome.timeSignature.split(separator: "/")
        return Int(components.first ?? "4") ?? 4
    }

}



