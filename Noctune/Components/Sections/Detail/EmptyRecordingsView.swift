//
//  EmptyRecordingsView.swift
//  Noctune
//
//  Created by Georgia Kanellis on 7/11/2025.
//

import SwiftUI

struct EmptyRecordingsView: View {
    var body: some View {
        VStack(spacing: 12) {
            Image(systemName: "waveform")
                .font(.system(size: 40))
                .foregroundColor(.noctuneOnSurface.opacity(0.5))
            
            Text("No recordings yet")
                .font(.headline)
                .foregroundColor(.noctuneOnSurface)
            
            Text("Tap the record button below to create your first recording")
                .font(.caption)
                .foregroundColor(.noctuneOnSurface.opacity(0.7))
                .multilineTextAlignment(.center)
        }
        .frame(maxWidth: .infinity)
        .padding(.vertical, 40)
        .background(emptyStateBackground)
        .padding(.horizontal)
    }
    
    private var emptyStateBackground: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(.ultraThinMaterial)
            RoundedRectangle(cornerRadius: 24, style: .continuous)
                .fill(Color.noctuneSurface.opacity(0.6))
        }
    }
}
