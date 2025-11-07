//
//  InstrumentCard.swift
//  Noctune
//
//  Created by Georgia Kanellis on 28/8/2025.
//

import SwiftUI

// MARK: - Reusable Instrument Card View

struct InstrumentCard: View {
    let instrument: Instrument

    var body: some View {
        VStack (spacing: 8) {
            VStack {
                Image(instrument.iconName)
                    .renderingMode(.template)
                    .resizable()
                    .scaledToFit()
                    .foregroundColor(.noctuneOnAccent)
                .padding(15)
                
            }
            .frame(width: 100, height: 100)
            .background(Color.noctuneAccent)
            .cornerRadius(24)
            
            Text(instrument.name)
                .font(.caption)
                .fontWeight(.semibold)
                .foregroundColor(.noctuneOnLanding)
            
        }
    }
    
}
