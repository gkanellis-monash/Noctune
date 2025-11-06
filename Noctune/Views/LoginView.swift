//
//  LoginView.swift
//  Noctune
//
//  Created by Georgia Kanellis on 25/8/2025.
//

import SwiftUI

// MARK: - View
struct LoginView: View {
    @Binding var isLoggedIn: Bool
    @State private var phase = false
    var namespace: Namespace.ID

    var body: some View {
        ZStack {
            WaveBackgroundAnimation()
                .ignoresSafeArea()

            VStack {
                Spacer()
                
                Text("NOCTUNE")
                    .font(.system(size: UIScreen.main.bounds.width * 0.15))
                    .fontWeight(.medium)
                    .fontDesign(.serif)
                    .foregroundColor(Color.noctuneOnLanding)
                    .padding()
                
                Spacer()
                
                Button(action: {
                    isLoggedIn = true
                }) {
                    Text("Hello!")
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.noctuneAccent)
                        .foregroundColor(.noctuneOnAccent)
                        .cornerRadius(30)
                        .padding(.horizontal, 60)
                        .fontWeight(.semibold)
                        .shadow(color: Color.noctuneOnLanding.opacity(0.4), radius: 9, x: 0, y: 4,)
                }
                Spacer()
            }
            .padding()
        }
        .ignoresSafeArea()
        
    }
}

struct LoginView_Previews: PreviewProvider {
    @Namespace static var previewNamespace
    
    static var previews: some View {
        LoginView(isLoggedIn: .constant(false), namespace: previewNamespace)
    }
}

