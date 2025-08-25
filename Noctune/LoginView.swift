//
//  ContentView.swift
//  Noctune
//
//  Created by Georgia Kanellis on 25/8/2025.
//

import SwiftUI

struct LoginView: View {
    @Binding var isLoggedIn: Bool
    @State private var phase = false

    
    var body: some View {
        ZStack {
            SplashBackground()

            VStack {
                Spacer()
                
                Text("NOCTUNE")
                    .font(.largeTitle)
                    .fontWeight(.bold)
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
                        .padding(.horizontal)
                        .fontWeight(.semibold)
                }

                
                Spacer()
            }
        }
        VStack {


        }
        .padding()
        
    }
}

struct LoginView_Previews: PreviewProvider {
    static var previews: some View {
        LoginView(isLoggedIn: .constant(false))
    }
}

