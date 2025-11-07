//
//  PrewarmingUtilities.swift
//  Noctune
//
//  Created by Georgia Kanellis on 7/11/2025.
//

import SwiftUI
import AVFoundation
import UIKit

/// Handles pre-warming of expensive systems to improve perceived app performance
class AppPrewarmingUtility {
    
    // MARK: - Public Methods
    
    /// Pre-warm all systems at app launch
    /// Call this once in NoctuneApp.init()
    static func prewarmAllSystems() {
        prewarmAudioSession()
        prewarmPermissions()
        prewarmKeyboardSystem()
        prewarmRecordingSystem()
    }
    
    // MARK: - Audio Session Pre-warming
    private static func prewarmAudioSession() {
        let audioSession = AVAudioSession.sharedInstance()
        do {
            try audioSession.setCategory(
                .playAndRecord,
                mode: .default,
                options: [.defaultToSpeaker, .allowBluetoothHFP]
            )
            try audioSession.setActive(true, options: [])
            print("✅ Audio session pre-warmed at app launch")
        } catch {
            print("⚠️ Failed to pre-warm audio session: \(error)")
        }
    }
    
    // MARK: - Keyboard System Pre-warming

    private static func prewarmKeyboardSystem() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
            // Create invisible text field offscreen
            let textField = UITextField()
            textField.frame = CGRect(x: -1000, y: -1000, width: 1, height: 1)
            textField.alpha = 0
            
            // Find the app's main window
            if let window = UIApplication.shared.connectedScenes
                .compactMap({ $0 as? UIWindowScene })
                .first?.windows.first {
                
                window.addSubview(textField)
                textField.becomeFirstResponder()  // Triggers keyboard loading
                
                // Immediately dismiss to clean up
                DispatchQueue.main.asyncAfter(deadline: .now() + 0.05) {
                    textField.resignFirstResponder()
                    textField.removeFromSuperview()
                    print("⌨️ Keyboard system pre-warmed at app launch")
                }
            }
        }
    }
    
    // MARK: - Recording System Pre-warming
    private static func prewarmRecordingSystem() {
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.5) {
            // Create a temporary recording manager to trigger initialization
            let tempRecordingManager = AudioRecordingManager()
            
            // Wait for permissions to be checked, then pre-warm
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.2) {
                tempRecordingManager.prewarmRecordingSystem()
            }
        }
    }
    
    // MARK: - Permissions Pre-warming

    private static func prewarmPermissions() {
        // Check microphone permissions at app launch
        let recordingManager = AudioRecordingManager()
        recordingManager.checkPermissions()
        
        print("🎤 Microphone permissions checked at app launch")
    }
}
