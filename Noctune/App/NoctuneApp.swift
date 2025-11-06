//
//  NoctuneApp.swift
//  Noctune
//
//  Created by Georgia Kanellis on 25/8/2025.
//

import SwiftUI
import AVFoundation

@main
struct NoctuneApp: App {
    @State private var isLoggedIn = false
    @Namespace private var animationNamespace
    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
    
    init() {
        // Pre-warm audio session on background thread
        DispatchQueue.global(qos: .userInitiated).async {
            let audioSession = AVAudioSession.sharedInstance()
            do {
                try audioSession.setCategory(
                    .playAndRecord,
                    mode: .default,
                    options: [.mixWithOthers, .allowBluetoothA2DP, .defaultToSpeaker]
                )
                try audioSession.setActive(true, options: [])
                print("✅ Audio session pre-warmed at app launch")
            } catch {
                print("⚠️ Failed to pre-warm audio session: \(error)")
            }
        }
    }

    var body: some Scene {
        WindowGroup {
            ZStack {
                if isLoggedIn {
                    MyInstrumentsView(namespace: animationNamespace)
                        .transition(.opacity)
                } else {
                    LoginView(isLoggedIn: $isLoggedIn, namespace: animationNamespace)
                        .transition(.opacity)
                }
            }
            .animation(.easeInOut(duration: 0.5), value: isLoggedIn)
        }
    }
}
