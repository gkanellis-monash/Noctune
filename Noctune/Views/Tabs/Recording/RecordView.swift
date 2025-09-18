//
//  RecordView.swift
//  Noctune
//
//  Created by Georgia Kanellis on 17/9/2025.
//


import SwiftUI

struct RecordView: View {
    var namespace: Namespace.ID
    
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
    
    static var previews: some View {
        RecordView(namespace: previewNamespace)
    }
}
