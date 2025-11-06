//
//  TuningForkView.swift
//  Noctune
//
//  Created by Georgia Kanellis on 7/11/2025.
//  Tuning fork tone generator interface
//

import SwiftUI

struct TuningForkView: View {
    @ObservedObject var toneGenerator: TuningForkManager
    
    @State private var selectedNote: String = "A"
    @State private var selectedOctave: Int = 4
    
    private let naturalNotes = ["C", "D", "E", "F", "G", "A", "B"]
    
    var body: some View {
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
                
                Text(String(format: "%.1f Hz", currentFrequency))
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
                
                PianoKeyboard(selectedNote: $selectedNote)
                    .padding(.horizontal)
            }
            
            // MARK: - Octave Selector
            VStack(spacing: 16) {
                Text("Select Octave")
                    .font(.caption)
                    .foregroundColor(.noctuneOnSurface.opacity(0.6))
                    .textCase(.uppercase)
                
                // Use simple Int values instead of Octave struct
                HStack(spacing: 12) {
                    ForEach([2, 3, 4, 5], id: \.self) { octave in
                        Button {
                            selectedOctave = octave
                        } label: {
                            Text("\(octave)")
                                .font(.body)
                                .fontWeight(.medium)
                                .foregroundColor(selectedOctave == octave ? .noctuneOnAccent : .noctuneOnSurface)
                                .frame(maxWidth: .infinity)
                                .padding(.vertical, 12)
                                .background(
                                    RoundedRectangle(cornerRadius: 12)
                                        .fill(selectedOctave == octave ? Color.noctuneAccent : Color.noctuneSurface.opacity(0.3))
                                )
                        }
                    }
                }
                .padding(.horizontal)
            }
            
            Spacer()
            
            // MARK: - Play/Stop Button
            Button {
                if toneGenerator.isPlaying {
                    toneGenerator.stopTone()
                } else {
                    toneGenerator.startTone(frequency: currentFrequency)
                }
            } label: {
                HStack(spacing: 12) {
                    Image(systemName: toneGenerator.isPlaying ? "stop.fill" : "play.fill")
                        .font(.title3)
                    
                    Text(toneGenerator.isPlaying ? "Stop Tone" : "Play Tone")
                        .fontWeight(.semibold)
                }
                .foregroundColor(.noctuneOnAccent)
                .frame(maxWidth: .infinity)
                .padding()
                .background(toneGenerator.isPlaying ? Color.noctuneDanger : Color.noctuneAccent)
                .cornerRadius(25)
                .shadow(color: Color.noctuneOnLanding.opacity(0.2), radius: 8, x: 0, y: 4)
            }
            .padding(.horizontal, 40)
            .padding(.bottom, 40)
        }
        .onChange(of: selectedNote) { oldValue, newValue in
            if toneGenerator.isPlaying {
                toneGenerator.updateTone(frequency: currentFrequency)
            }
        }
        .onChange(of: selectedOctave) { oldValue, newValue in
            if toneGenerator.isPlaying {
                toneGenerator.updateTone(frequency: currentFrequency)
            }
        }
    }
    
    // MARK: - Computed Properties
    
    private var currentFrequency: Double {
        noteToFrequency(note: selectedNote, octave: selectedOctave)
    }
    
    // MARK: - Note to Frequency Conversion
    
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
}

// MARK: - Piano Keyboard Component

struct PianoKeyboard: View {
    @Binding var selectedNote: String
    
    private let naturalNotes = ["C", "D", "E", "F", "G", "A", "B"]
    
    var body: some View {
        GeometryReader { geometry in
            let totalWidth = geometry.size.width
            let buttonSize: CGFloat = 50
            let sharpSize: CGFloat = 40
            let spacing: CGFloat = (totalWidth - (7 * buttonSize)) / 8
            
            ZStack(alignment: .topLeading) {
                // MARK: - Natural Notes (White Keys)
                HStack(spacing: spacing) {
                    ForEach(naturalNotes, id: \.self) { note in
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
                .padding(.top, 45)
                
                // MARK: - Sharp Notes (Black Keys)
                sharpButton("C#", size: sharpSize)
                    .offset(x: spacing + buttonSize + spacing/2 - sharpSize/2, y: 0)
                
                sharpButton("D#", size: sharpSize)
                    .offset(x: spacing + buttonSize*2 + spacing*2 + spacing/2 - sharpSize/2, y: 0)
                
                sharpButton("F#", size: sharpSize)
                    .offset(x: spacing + buttonSize*4 + spacing*4 + spacing/2 - sharpSize/2, y: 0)
                
                sharpButton("G#", size: sharpSize)
                    .offset(x: spacing + buttonSize*5 + spacing*5 + spacing/2 - sharpSize/2, y: 0)
                
                sharpButton("A#", size: sharpSize)
                    .offset(x: spacing + buttonSize*6 + spacing*6 + spacing/2 - sharpSize/2, y: 0)
            }
        }
        .frame(height: 95)
    }
    
    // MARK: - Sharp Button Helper
    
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
}

// MARK: - Preview

struct TuningForkView_Previews: PreviewProvider {
    static var previews: some View {
        TuningForkView(toneGenerator: TuningForkManager.shared)
            .background(Color.noctunePrimaryBackground)
    }
}
