//
//  MetronomeModal.swift
//  Noctune
//
//  Created by Georgia Kanellis on 30/10/2025.
//
//  Modal for metronome settings
//

import SwiftUI

struct MetronomeModal: View {
    @Environment(\.dismiss) var dismiss
    @Binding var bpm: Int
    @Binding var timeSignature: String
    @Binding var isEnabled: Bool
    
    @State private var selectedSubdivision: NoteSubdivision = .quarter
    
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
                            if bpm > 40 {
                                bpm -= 1
                            }
                        } label: {
                            Image(systemName: "minus.circle.fill")
                                .font(.system(size: 44))
                                .foregroundColor(.noctuneAccent)
                        }
                        
                        VStack(spacing: 4) {
                            Text("\(bpm)")
                                .font(.system(size: 72, weight: .bold, design: .rounded))
                                .foregroundColor(.noctuneAccent)
                            
                            Text("BPM")
                                .font(.subheadline)
                                .foregroundColor(.noctuneOnSurface.opacity(0.6))
                        }
                        
                        Button {
                            if bpm < 300 {
                                bpm += 1
                            }
                        } label: {
                            Image(systemName: "plus.circle.fill")
                                .font(.system(size: 44))
                                .foregroundColor(.noctuneAccent)
                        }
                    }
                    
                    // BPM Slider
                    Slider(value: Binding(
                        get: { Double(bpm) },
                        set: { bpm = Int($0) }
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
                                isSelected: timeSignature == sig
                            ) {
                                timeSignature = sig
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
                                isSelected: selectedSubdivision == subdivision
                            ) {
                                selectedSubdivision = subdivision
                            }
                        }
                    }
                }
                
                Spacer()
                
                // MARK: - Done Button
                Button {
                    isEnabled = true
                    dismiss()
                } label: {
                    Text("Done")
                        .fontWeight(.semibold)
                        .foregroundColor(.noctuneOnAccent)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.noctuneAccent)
                        .cornerRadius(25)
                }
                .padding(.horizontal, 40)
                .padding(.bottom, 40)
            }
        }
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

// MARK: - Preview

struct MetronomeModal_Previews: PreviewProvider {
    static var previews: some View {
        MetronomeModal(
            bpm: .constant(120),
            timeSignature: .constant("4/4"),
            isEnabled: .constant(false)
        )
    }
}
