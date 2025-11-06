//
//  FloatingRecordButton.swift
//  Noctune
//
//  Created by Georgia Kanellis on 7/11/2025.
//

import SwiftUI

struct FloatingRecordButton: View {
    let piece: MusicPiece
    @ObservedObject var recordingContext: RecordingContext
    @Binding var selectedTab: TabItem
    
    var body: some View {
        ZStack {
            // Gradient overlay
            gradientOverlay
            
            // Button
            VStack {
                Spacer()
                
                recordButton
                    .padding(.horizontal, 24)
                    .padding(.bottom, 34)
            }
        }
    }
    
    // MARK: - Components
    
    private var gradientOverlay: some View {
        VStack {
            Spacer()
            
            overlayContent
                .frame(height: 160)
                .mask(
                    LinearGradient(
                        gradient: Gradient(colors: [.clear, .black]),
                        startPoint: .top,
                        endPoint: .bottom
                    )
                )
                .allowsHitTesting(false)
        }
    }
    
    private var overlayContent: some View {
        ZStack {
            Rectangle()
                .fill(.ultraThinMaterial)
            
            fadeGradient
        }
    }
    
    private var fadeGradient: some View {
        LinearGradient(
            gradient: Gradient(stops: [
                .init(color: .clear, location: 0.0),
                .init(color: Color.noctuneSecondaryBackground.opacity(0.7), location: 0.4),
                .init(color: Color.noctuneSecondaryBackground.opacity(0.9), location: 1.0)
            ]),
            startPoint: .top,
            endPoint: .bottom
        )
    }
    
    private var recordButton: some View {
        Button(action: {
            recordingContext.setPreselectedPiece(piece)
            selectedTab = .record
        }) {
            HStack {
                Image(systemName: "mic.fill")
                    .font(.title3)
                Text("Record")
                    .fontWeight(.semibold)
            }
            .foregroundColor(.noctuneOnAccent)
            .frame(maxWidth: .infinity)
            .padding()
            .background(Color.noctuneAccent)
            .cornerRadius(25)
            .shadow(color: Color.noctuneOnLanding.opacity(0.2), radius: 8, x: 0, y: 4)
        }
    }
}
