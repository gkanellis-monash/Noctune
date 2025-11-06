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
        
        // Pre-warm keyboard system on main thread
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            // Create and immediately dismiss a text field to initialize keyboard
            let textField = UITextField()
            textField.frame = CGRect(x: -1000, y: -1000, width: 1, height: 1)  // Offscreen
            textField.alpha = 0  // Invisible
            
            if let window = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .first?.windows.first {
                
                window.addSubview(textField)
                textField.becomeFirstResponder()
                
                // Dismiss after a tiny delay
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                    textField.resignFirstResponder()
                    textField.removeFromSuperview()
                    print("⌨️ Keyboard system pre-warmed at app launch")
                }
            }
        }
        
        // Pre-warm recording system after keyboard on background thread
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            // Create a temporary recording manager to pre-warm
            let tempRecordingManager = AudioRecordingManager()
            
            // Wait for permissions to be checked
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                tempRecordingManager.prewarmRecordingSystem()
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
