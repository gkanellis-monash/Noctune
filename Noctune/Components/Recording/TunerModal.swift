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
    
    // Connect to TunerEngine singleton
    @ObservedObject private var tuner = TunerEngine.shared
    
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
                TunerDialView(cents: tuner.cents)  // ← Access from tuner
                
                // MARK: - Note Display
                VStack(spacing: 8) {
                    HStack(alignment: .top, spacing: 4) {
                        Text(tuner.detectedNote)  // ← Access from tuner
                            .font(.system(size: 72, weight: .bold, design: .rounded))
                            .foregroundColor(.noctuneAccent)
                        
                        Text("\(tuner.detectedOctave)")  // ← Access from tuner
                            .font(.system(size: 36, weight: .semibold))
                            .foregroundColor(.noctuneAccent.opacity(0.7))
                            .offset(y: 8)
                    }
                    
                    Text(accidentalText)
                        .font(.title3)
                        .foregroundColor(.noctuneOnSurface.opacity(0.7))
                    
                    Text(String(format: "%.1f Hz", tuner.detectedFrequency))  // ← Access from tuner
                        .font(.subheadline)
                        .foregroundColor(.noctuneOnSurface.opacity(0.5))
                }
                
                Spacer()
                
                // MARK: - Tuning Indicator
                HStack(spacing: 12) {
                    Image(systemName: "arrow.down")
                        .foregroundColor(tuner.cents < -5 ? .red : .clear)
                    
                    Text(tuningStatus)
                        .font(.headline)
                        .foregroundColor(tuningStatusColor)
                    
                    Image(systemName: "arrow.up")
                        .foregroundColor(tuner.cents > 5 ? .red : .clear)
                }
                .padding()
                .background(Color.noctuneSurface.opacity(0.5))
                .cornerRadius(12)
                
                Spacer()
            }
        }
        .onAppear {
            tuner.startListening()  // ← Start the tuner
        }
        .onDisappear {
            tuner.stopListening()  // ← Stop the tuner
        }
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
    
    private var tuningStatus: String {
        if abs(tuner.cents) < 5 {
            return "Perfect!"
        } else if abs(tuner.cents) < 15 {
            return "Close"
        } else {
            return "Adjust"
        }
    }
    
    private var tuningStatusColor: Color {
        if abs(tuner.cents) < 5 {
            return .green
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
                    Color.noctuneSurface.opacity(0.3),
                    style: StrokeStyle(
                        lineWidth: 8,
                        lineCap: .round
                    )
                )
                .frame(width: 220, height: 220)
                .rotationEffect(.degrees(90))
            
            // MARK: - Tick Marks
            ForEach(-5...5, id: \.self) { tick in
                tickMark(for: tick)
            }
            
            // MARK: - Center Marker
            Rectangle()
                .fill(Color.green)
                .frame(width: 3, height: 15)
                .offset(y: -115)
            
            // MARK: - Rotating Needle
            ZStack {
                // Needle body
                RoundedRectangle(cornerRadius: 2)
                    .fill(Color.noctuneAccent)
                    .frame(width: 4, height: 90)
                    .offset(y: -45)
                
                // Pivot circle at center
                Circle()
                    .fill(Color.noctuneAccent)
                    .frame(width: 12, height: 12)
            }
            .rotationEffect(.degrees(needleAngle), anchor: .center)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: cents)
        }
    }
    
    // MARK: - Helper Functions
    
    private func tickMark(for position: Int) -> some View {
        let angle = Double(position) * 18
        let isMajor = position == 0
        
        return Rectangle()
            .fill(Color.noctuneOnSurface.opacity(isMajor ? 0.8 : 0.3))
            .frame(width: 2, height: isMajor ? 12 : 6)
            .offset(y: -110)
            .rotationEffect(.degrees(angle))
    }
    
    private var needleAngle: Double {
        return (cents / 50) * 90
    }
}

// MARK: - Preview

struct TunerModal_Previews: PreviewProvider {
    static var previews: some View {
        TunerModal()
    }
}
