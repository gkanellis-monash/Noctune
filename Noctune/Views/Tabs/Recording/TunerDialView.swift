//
//  TunerDialView.swift
//  Noctune
//
//  Created by Georgia Kanellis on 7/11/2025.
//  Radial chromatic tuner display
//

import SwiftUI

struct TunerDialView: View {
    @ObservedObject var tuner: TunerEngine
    
    var body: some View {
        VStack(spacing: 20) {
            // MARK: - Tuner Dial
            TunerDialGauge(cents: tuner.cents)
                .shadow(color: Color.black.opacity(0.2), radius: 20, x: 0, y: 10)
            
            // MARK: - Note Display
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
                
                // MARK: - Tuning Status Badge
                HStack(spacing: 8) {
                    Circle()
                        .fill(tuningStatusColor)
                        .frame(width: 8, height: 8)
                    
                    Text(tuningStatusText)
                        .font(.headline)
                        .foregroundColor(tuningStatusColor)
                }
                .padding(.horizontal, 16)
                .padding(.vertical, 8)
                .background(
                    Capsule()
                        .fill(tuningStatusColor.opacity(0.1))
                )
                
                // MARK: - Cents Display
                HStack(spacing: 4) {
                    Text(tuner.cents >= 0 ? "+" : "")
                    Text(String(format: "%.0f", tuner.cents))
                    Text("cents")
                }
                .font(.caption)
                .foregroundColor(.noctuneOnSurface.opacity(0.6))
                
                // MARK: - Frequency Display
                Text(String(format: "%.1f Hz", tuner.detectedFrequency))
                    .font(.subheadline)
                    .foregroundColor(.noctuneOnSurface.opacity(0.5))
            }
            .padding(.top, 20)
            
            // MARK: - Reference Info Card
            referenceInfoCard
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
    
    // MARK: - Computed Properties
    
    private var tuningStatusText: String {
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
            return Color.orange
        } else {
            return .red
        }
    }
}

// MARK: - Tuner Dial Gauge Component

struct TunerDialGauge: View {
    let cents: Double  // -50 to +50
    
    var body: some View {
        ZStack {
            // MARK: - Background Arcs
            
            // Out of tune arc (full range)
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
            
            // Almost in tune arc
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
            
            // In tune arc (center)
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
            
            // MARK: - Needle
            ZStack {
                // Needle body
                RoundedRectangle(cornerRadius: 4)
                    .fill(Color.noctuneAccent)
                    .frame(width: 5, height: 120)
                    .offset(y: -65)
                
                // Pivot circle
                Circle()
                    .fill(Color.noctuneAccent)
                    .frame(width: 20, height: 20)
            }
            .rotationEffect(.degrees(needleAngle), anchor: .center)
            .animation(.spring(response: 0.3, dampingFraction: 0.7), value: cents)
        }
    }
    
    // MARK: - Tick Mark Helper
    
    private func tickMark(for position: Int) -> some View {
        let angle = Double(position) * 18
        let isMajor = position == 0
        let isOuterTick = abs(position) >= 4
        let tickColor = isOuterTick ? Color.noctuneOnSurface : Color.noctuneSurface
        
        return RoundedRectangle(cornerRadius: 2)
            .fill(tickColor)
            .frame(width: 2, height: isMajor ? 12 : 6)
            .offset(y: -110)
            .rotationEffect(.degrees(angle))
            .opacity(0.8)
    }
    
    // MARK: - Needle Angle Calculation
    
    private var needleAngle: Double {
        return (cents / 50) * 90
    }
}

// MARK: - Preview

struct TunerDialView_Previews: PreviewProvider {
    static var previews: some View {
        TunerDialView(tuner: TunerEngine.shared)
            .background(Color.noctunePrimaryBackground)
    }
}
