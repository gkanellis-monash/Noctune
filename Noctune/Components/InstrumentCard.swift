//
//  InstrumentCard.swift
//  Noctune
//
//  Created by Georgia Kanellis on 28/8/2025.
//

import SwiftUI

// MARK: - Reusable Instrument Card View
struct InstrumentCard: View {
    let instrument: MyInstrumentsView.Instrument

    var body: some View {
        HStack(spacing: 16) {
            Image(systemName: instrument.iconName)
                .resizable()
                .scaledToFit()
                .frame(width: 40, height: 40)
                .foregroundColor(.noctuneAccent)

            VStack(alignment: .leading, spacing: 4) {
                Text(instrument.name)
                    .font(.headline)
                    .foregroundColor(.noctuneOnSurface)

                Text("Goal: \(instrument.practiceGoal)")
                    .font(.subheadline)
                    .foregroundColor(.noctuneOnTertiary)
            }
            Spacer()
            
            
        }
        .padding()
        .background(Color.noctuneSurface)
        .cornerRadius(20)
//        .shadow(color: Color.black.opacity(0.05), radius: 4, y: 2)
//
//        .padding(.horizontal, 100)
//        .padding(.vertical)
    }
    
}
