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
    
    @State private var currentNote: String = "A"
    @State private var currentOctave: Int = 4
    @State private var cents: Double = 0  // -50 to +50 cents deviation
    @State private var frequency: Double = 440.0
    
    var body: some View {
        ZStack {
            Color.noctunePrimaryBackground.ignoresSafeArea()
            
            VStack(spacing: 40) {
                // MARK: - Header
                HStack {
                    Spacer()
                    
                    Text("Tuner")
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
                
                // MARK: - Tuner Dial
                TunerDialView(cents: cents)
                
                // MARK: - Note Display
                VStack(spacing: 8) {
                    HStack(alignment: .top, spacing: 4) {
                        Text(currentNote)
                            .font(.system(size: 72, weight: .bold, design: .rounded))
                            .foregroundColor(.noctuneAccent)
                        
                        Text("\(currentOctave)")
                            .font(.system(size: 36, weight: .semibold))
                            .foregroundColor(.noctuneAccent.opacity(0.7))
                            .offset(y: 8)
                    }
                    
                    Text(accidentalText)
                        .font(.title3)
                        .foregroundColor(.noctuneOnSurface.opacity(0.7))
                    
                    Text(String(format: "%.1f Hz", frequency))
                        .font(.subheadline)
                        .foregroundColor(.noctuneOnSurface.opacity(0.5))
                }
                
                Spacer()
                
                // MARK: - Tuning Indicator
                HStack(spacing: 12) {
                    Image(systemName: "arrow.down")
                        .foregroundColor(cents < -5 ? .red : .clear)
                    
                    Text(tuningStatus)
                        .font(.headline)
                        .foregroundColor(tuningStatusColor)
                    
                    Image(systemName: "arrow.up")
                        .foregroundColor(cents > 5 ? .red : .clear)
                }
                .padding()
                .background(Color.noctuneSurface.opacity(0.5))
                .cornerRadius(12)
                
                Spacer()
            }
        }
        .onAppear {
            // TODO: Start audio input for tuner
        }
        .onDisappear {
            // TODO: Stop audio input
        }
    }
    
    // MARK: - Computed Properties
    
    private var accidentalText: String {
        if abs(cents) < 5 {
            return "In Tune"
        } else if cents < 0 {
            return "Flat"
        } else {
            return "Sharp"
        }
    }
    
    private var tuningStatus: String {
        if abs(cents) < 5 {
            return "Perfect!"
        } else if abs(cents) < 15 {
            return "Close"
        } else {
            return "Adjust"
        }
    }
    
    private var tuningStatusColor: Color {
        if abs(cents) < 5 {
            return .green
        } else if abs(cents) < 15 {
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
            // Background arc
            Circle()
                .trim(from: 0.25, to: 0.75)
                .stroke(Color.noctuneSurface, lineWidth: 20)
                .frame(width: 200, height: 200)
                .rotationEffect(.degrees(90))
            
            // Tuning indicator arc
            Circle()
                .trim(from: 0.25, to: 0.25 + tuningProgress)
                .stroke(tuningColor, lineWidth: 20)
                .frame(width: 200, height: 200)
                .rotationEffect(.degrees(90))
                .animation(.spring(), value: cents)
            
            // Center marker
            Rectangle()
                .fill(Color.noctuneOnSurface)
                .frame(width: 2, height: 30)
                .offset(y: -100)
            
            // Needle
            Rectangle()
                .fill(Color.noctuneAccent)
                .frame(width: 4, height: 80)
                .offset(y: -40)
                .rotationEffect(.degrees(needleAngle))
                .animation(.spring(response: 0.3), value: cents)
        }
    }
    
    private var tuningProgress: Double {
        let normalized = (cents + 50) / 100  // Convert -50...50 to 0...1
        return normalized * 0.5  // Scale to 0...0.5 (half circle)
    }
    
    private var needleAngle: Double {
        return (cents / 50) * 90  // -90 to +90 degrees
    }
    
    private var tuningColor: Color {
        if abs(cents) < 5 {
            return .green
        } else if abs(cents) < 15 {
            return .yellow
        } else {
            return .red
        }
    }
}

// MARK: - Preview

struct TunerModal_Previews: PreviewProvider {
    static var previews: some View {
        TunerModal()
    }
}
