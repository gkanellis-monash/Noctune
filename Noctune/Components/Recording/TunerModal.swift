//
//  TunerModal.swift
//  Noctune
//
//  Created by Georgia Kanellis on 31/10/2025.
//  Modal for tuner functionality
//

import SwiftUI

struct TunerModal: View {
    @Environment(\.dismiss) var dismiss
    @ObservedObject private var tuner = TunerEngine.shared
    
    // ⭐ Mode selection
    @State private var selectedMode: TunerMode = .radial
    
    // ⭐ Tuning fork settings
    @State private var selectedNote: String = "A"
    @State private var selectedOctave: Int = 4
    @State private var isPlayingTone: Bool = false
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.noctunePrimaryBackground.ignoresSafeArea()
                
                VStack(spacing: 20) {
                    
                    // MARK: - Mode Segmented Control (Using Custom Component)
                    SegmentedControl(
                        options: TunerMode.allCases,
                        selection: $selectedMode
                    )
                    .padding(.horizontal)
                    .padding(.top, 10)
                    
                    Spacer()
                    
                    // MARK: - Conditional Content Based on Mode
                    if selectedMode == .radial {
                        radialTunerView
                    } else {
                        tuningForkView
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
            if selectedMode == .radial {
                tuner.startListening()
            }
        }
        .onDisappear {
            tuner.stopListening()
            stopTone()
        }
        .onChange(of: selectedMode) { oldValue, newValue in
            handleModeChange(from: oldValue, to: newValue)
        }
        // ⭐ NEW: Watch for note/octave changes and update tone
        .onChange(of: selectedNote) { oldValue, newValue in
            if isPlayingTone {
                updateTone()
            }
        }
        .onChange(of: selectedOctave) { oldValue, newValue in
            if isPlayingTone {
                updateTone()
            }
        }
    }
    
    // MARK: - Radial Tuner View
    
    private var radialTunerView: some View {
        VStack(spacing: 20) {
            TunerDialView(cents: tuner.cents)
                .shadow(color: Color.black.opacity(0.2), radius: 20, x: 0, y: 10)
            
            VStack(spacing: 8) {
                HStack(alignment: .top, spacing: 4) {
                    Text(tuner.detectedNote)
                        .font(.system(size: 72, weight: .semibold, design: .rounded))
                        .foregroundColor(.noctuneOnLanding)
                    
                    Text("\(tuner.detectedOctave)")
                        .font(.system(size: 36, weight: .semibold))
                        .foregroundColor(.noctuneOnLanding.opacity(0.7))
                        .offset(y: 8)
                }
                
                HStack(spacing: 8) {
                    Circle()
                        .fill(tuningStatusColor)
                        .frame(width: 8, height: 8)
                    
                    Text(accidentalText)
                        .font(.headline)
                        .foregroundColor(tuningStatusColor)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(tuningStatusColor.opacity(0.1))
                )
                
                HStack(spacing: 4) {
                    Text(tuner.cents >= 0 ? "+" : "")
                    Text(String(format: "%.0f", tuner.cents))
                    Text("cents")
                }
                .font(.caption)
                .foregroundColor(.noctuneOnSurface.opacity(0.6))
                
                Text(String(format: "%.1f Hz", tuner.detectedFrequency))
                    .font(.subheadline)
                    .foregroundColor(.noctuneOnSurface.opacity(0.5))
            }
            .padding(.top, 20)
            
            referenceInfoCard
        }
    }
    
    // MARK: - Tuning Fork View
    
    private var tuningForkView: some View {
        VStack(spacing: 30) {
            
            // MARK: - Selected Note Display
            VStack(spacing: 12) {
                HStack(alignment: .top, spacing: 4) {
                    Text(selectedNote)
                        .font(.system(size: 72, weight: .semibold, design: .rounded))
                        .foregroundColor(.noctuneOnLanding)
                    
                    Text("\(selectedOctave)")
                        .font(.system(size: 36, weight: .semibold))
                        .foregroundColor(.noctuneOnLanding.opacity(0.7))
                        .offset(y: 8)
                }
                
                Text(String(format: "%.1f Hz", noteToFrequency(note: selectedNote, octave: selectedOctave)))
                    .font(.subheadline)
                    .foregroundColor(.noctuneOnSurface.opacity(0.5))
            }
            .padding(.top, 20)
            
            // MARK: - Piano Keyboard Note Selector
            VStack(spacing: 16) {
                Text("Select Note")
                    .font(.caption)
                    .foregroundColor(.noctuneOnSurface.opacity(0.6))
                    .textCase(.uppercase)
                
                GeometryReader { geometry in
                    let totalWidth = geometry.size.width
                    let buttonSize: CGFloat = 50  // Circle diameter for natural notes
                    let sharpSize: CGFloat = 40   // Smaller circles for sharps
                    let spacing: CGFloat = (totalWidth - (7 * buttonSize)) / 8  // Equal spacing
                    
                    ZStack(alignment: .topLeading) {
                        // MARK: - Natural Notes Row (Bottom) - Circles
                        HStack(spacing: spacing) {
                            ForEach(Array(naturalNotes.enumerated()), id: \.element) { index, note in
                                Button {
                                    selectedNote = note
                                } label: {
                                    Text(note)
                                        .font(.title3)
                                        .fontWeight(.semibold)
                                        .foregroundColor(selectedNote == note ? .noctuneOnAccent : .noctuneOnSurface.opacity(0.6))
                                        .frame(width: buttonSize, height: buttonSize)
                                        .background(
                                            Circle()
                                                .fill(selectedNote == note ? Color.noctuneAccent : Color.noctuneSurface.opacity(0.3))
                                        )
                                }
                            }
                        }
                        .padding(.horizontal, spacing)
                        .padding(.top, 45)  // Make room for sharps above
                        
                        // MARK: - Sharp Notes (Top) - Smaller Circles
                        // C# - between C and D
                        sharpButton("C#", size: sharpSize)
                            .offset(x: spacing + buttonSize + spacing/2 - sharpSize/2, y: 0)
                        
                        // D# - between D and E
                        sharpButton("D#", size: sharpSize)
                            .offset(x: spacing + buttonSize*2 + spacing*2 + spacing/2 - sharpSize/2, y: 0)
                        
                        // F# - between F and G (after E-F gap)
                        sharpButton("F#", size: sharpSize)
                            .offset(x: spacing + buttonSize*4 + spacing*4 + spacing/2 - sharpSize/2, y: 0)
                        
                        // G# - between G and A
                        sharpButton("G#", size: sharpSize)
                            .offset(x: spacing + buttonSize*5 + spacing*5 + spacing/2 - sharpSize/2, y: 0)
                        
                        // A# - between A and B
                        sharpButton("A#", size: sharpSize)
                            .offset(x: spacing + buttonSize*6 + spacing*6 + spacing/2 - sharpSize/2, y: 0)
                    }
                }
                .frame(height: 95)  // Total height for both rows
                .padding(.horizontal)
            }
            
            // MARK: - Octave Selector (Using Custom SegmentedControl)
            VStack(spacing: 16) {
                Text("Select Octave")
                    .font(.caption)
                    .foregroundColor(.noctuneOnSurface.opacity(0.6))
                    .textCase(.uppercase)
                
                SegmentedControl(
                    options: [
                        Octave(value: 2),
                        Octave(value: 3),
                        Octave(value: 4),
                        Octave(value: 5)
                    ],
                    selection: Binding(
                        get: { Octave(value: selectedOctave) },
                        set: { selectedOctave = $0.value }
                    )
                )
                .padding(.horizontal)
            }
            
            Spacer()
            
            // MARK: - Play Button
            Button {
                if isPlayingTone {
                    stopTone()
                } else {
                    playTone()
                }
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: isPlayingTone ? "stop.fill" : "play.fill")
                        .font(.title3)
                    
                    Text(isPlayingTone ? "Stop Tone" : "Play Tone")
                        .fontWeight(.semibold)
                }
                .foregroundColor(.noctuneOnAccent)
                .frame(maxWidth: .infinity)
                .padding()
                .background(isPlayingTone ? Color.noctuneDanger : Color.noctuneAccent)
                .cornerRadius(25)
                .shadow(color: Color.noctuneOnLanding.opacity(0.2), radius: 8, x: 0, y: 4)
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 40)
        }
    }
    
    // MARK: - Reference Info Card
    
    private var referenceInfoCard: some View {
        HStack(spacing: 20) {
            VStack(spacing: 4) {
                Text("REFERENCE")
                    .font(.caption2)
                    .foregroundColor(.noctuneOnSurface.opacity(0.4))
                Text("A4 = 440 Hz")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.noctuneOnSurface.opacity(0.6))
            }
            
            Divider()
                .frame(height: 30)
                .background(Color.noctuneOnSurface.opacity(0.2))
            
            VStack(spacing: 4) {
                Text("ACCURACY")
                    .font(.caption2)
                    .foregroundColor(.noctuneOnSurface.opacity(0.4))
                Text("±1 cent")
                    .font(.caption)
                    .fontWeight(.medium)
                    .foregroundColor(.noctuneOnSurface.opacity(0.6))
            }
        }
        .padding(.horizontal, 24)
        .padding(.vertical, 12)
        .background(
            RoundedRectangle(cornerRadius: 12)
                .fill(Color.noctuneSurface.opacity(0.3))
        )
        .padding(.horizontal)
    }
    
    private let naturalNotes = ["C", "D", "E", "F", "G", "A", "B"]
    private let sharpNotes = ["C#", "D#", "F#", "G#", "A#"]

    
    // MARK: - Helper Functions
    
    // Helper method for sharp buttons
    private func sharpButton(_ note: String, size: CGFloat) -> some View {
        Button {
            selectedNote = note
        } label: {
            Text(note)
                .font(.subheadline)
                .fontWeight(.semibold)
                .foregroundColor(selectedNote == note ? .noctuneOnAccent : .noctuneOnSurface.opacity(0.6))
                .frame(width: size, height: size)
                .background(
                    Circle()
                        .fill(selectedNote == note ? Color.noctuneAccent.opacity(0.9) : Color.noctuneSurface.opacity(0.5))
                )
        }
    }
    
    private func handleModeChange(from oldMode: TunerMode, to newMode: TunerMode) {
        if newMode == .radial {
            stopTone()
            tuner.startListening()
        } else {
            tuner.stopListening()
        }
    }
    
    private func playTone() {
        let frequency = noteToFrequency(note: selectedNote, octave: selectedOctave)
        ToneGenerator.shared.startTone(frequency: frequency)
        isPlayingTone = true
    }
    
    private func stopTone() {
        ToneGenerator.shared.stopTone()
        isPlayingTone = false
    }
    
    // ⭐ NEW: Update tone when note/octave changes while playing
    private func updateTone() {
        let frequency = noteToFrequency(note: selectedNote, octave: selectedOctave)
        ToneGenerator.shared.updateTone(frequency: frequency)
    }
    
    private func noteToFrequency(note: String, octave: Int) -> Double {
        let noteIndex: Int
        switch note {
        case "C": noteIndex = 0
        case "C#": noteIndex = 1
        case "D": noteIndex = 2
        case "D#": noteIndex = 3
        case "E": noteIndex = 4
        case "F": noteIndex = 5
        case "F#": noteIndex = 6
        case "G": noteIndex = 7
        case "G#": noteIndex = 8
        case "A": noteIndex = 9
        case "A#": noteIndex = 10
        case "B": noteIndex = 11
        default: noteIndex = 9
        }
        
        let midiNote = (octave + 1) * 12 + noteIndex
        let frequency = 440.0 * pow(2.0, Double(midiNote - 69) / 12.0)
        
        return frequency
    }
    
    // MARK: - Computed Properties
    
    private var accidentalText: String {
        if abs(tuner.cents) < 5 {
            return "In Tune"
        } else if tuner.cents < 0 {
            return "Flat"
        } else {
            return "Sharp"
        }
    }
    
    private var tuningStatusColor: Color {
        if abs(tuner.cents) < 5 {
            return .noctuneSuccess
        } else if abs(tuner.cents) < 15 {
            return .yellow
        } else {
            return .red
        }
    }

}

// MARK: - Tuner Dial View

struct TunerDialView: View {
    let cents: Double  // -50 to +50
    
    var body: some View {
        ZStack {
            // MARK: - Static Reference Arc
            Circle()
                .trim(from: 0.25, to: 0.75)
                .stroke(
                    Color.noctuneSurface.opacity(0.6),
                    style: StrokeStyle(
                        lineWidth: 18,
                        lineCap: .round
                    )
                )
                .frame(width: 220, height: 220)
                .rotationEffect(.degrees(90))
            
            // MARK: - Static Almost In Tune Reference Arc
            Circle()
                .trim(from: 0.35, to: 0.65)
                .stroke(
                    Color.noctuneButtonBackground.opacity(0.7),
                    style: StrokeStyle(
                        lineWidth: 18,
                        lineCap: .round
                    )
                )
                .frame(width: 220, height: 220)
                .rotationEffect(.degrees(90))
            
            // MARK: - Static In Tune Reference Arc
            Circle()
                .trim(from: 0.45, to: 0.55)
                .stroke(
                    Color.noctuneSuccess,
                    style: StrokeStyle(
                        lineWidth: 18,
                        lineCap: .round
                    )
                )
                .frame(width: 220, height: 220)
                .rotationEffect(.degrees(90))
            
            // MARK: - Tick Marks
            ForEach(-5...5, id: \.self) { tick in
                tickMark(for: tick)
            }
            
            // MARK: - Rotating Needle
            ZStack {
                // Needle body
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.noctuneAccent)
                    .frame(width: 5, height: 120)
                    .offset(y: -65)
                
                // Pivot circle at center
                Circle()
                    .fill(Color.noctuneAccent)
                    .frame(width: 20, height: 20)
            }
            .rotationEffect(.degrees(needleAngle), anchor: .center)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: cents)
        }
    }
    
    // MARK: - Helper Functions
    
    private func tickMark(for position: Int) -> some View {
        let angle = Double(position) * 18
        let isMajor = position == 0
        
        // Determine color based on distance from center
        let isOuterTick = abs(position) >= 4
        let tickColor = isOuterTick ? Color.noctuneOnSurface : Color.noctuneSurface
        
        return RoundedRectangle(cornerRadius: 2)
            .fill(tickColor)
            .frame(width: 2, height: isMajor ? 12 : 6)
            .offset(y: -110)
            .rotationEffect(.degrees(angle))
            .opacity(0.8)
    }
    
    private var needleAngle: Double {
        return (cents / 50) * 90
    }
}


