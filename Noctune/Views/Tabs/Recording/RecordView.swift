//
//  RecordView.swift
//  Noctune
//
//  Created by Georgia Kanellis on 17/9/2025.
//


import SwiftUI

// MARK: - View
struct RecordView: View {
    var namespace: Namespace.ID
    let instrument: Instrument
    
    var body: some View {
        NavigationView {
            ZStack {
                WaveBackground()
                
                VStack {
                    Text("Record")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.noctuneOnLanding)
                        .padding()
                    
                    Text("Recording functionality will be built here")
                        .foregroundColor(.noctuneOnSurface)
                        .padding()
                    
                    Spacer()
                }
            }
            .navigationTitle("Record")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct RecordView_Previews: PreviewProvider {
    @Namespace static var previewNamespace
    let instrument: Instrument
    
    static var previews: some View {
        RecordView(namespace: previewNamespace, instrument: Instrument(name: "Piano", iconName: "pianokeys"))
    }
}
