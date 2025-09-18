//
//  ProfileView.swift
//  Noctune
//
//  Created by Georgia Kanellis on 17/9/2025.
//

import SwiftUI

struct ProfileView: View {
    var namespace: Namespace.ID
    
    var body: some View {
        NavigationView {
            ZStack {
                WaveBackground()
                
                VStack {
                    Text("Profile")
                        .font(.title2)
                        .fontWeight(.semibold)
                        .foregroundColor(.noctuneOnLanding)
                        .padding()
                    
                    Text("Profile and settings will be built here")
                        .foregroundColor(.noctuneOnSurface)
                        .padding()
                    
                    Spacer()
                }
            }
            .navigationTitle("Profile")
            .navigationBarTitleDisplayMode(.inline)
        }
    }
}

struct ProfileView_Previews: PreviewProvider {
    @Namespace static var previewNamespace
    
    static var previews: some View {
        ProfileView(namespace: previewNamespace)
    }
}
