//
//  SettingsViewControllerWrapper.swift
//  Noctune
//
//  Created by Georgia Kanellis on 7/11/2025.
//

import SwiftUI
import UIKit

struct SettingsViewControllerWrapper: UIViewControllerRepresentable {
    
    // Callback to notify parent when notification settings tapped
    let onNotificationSettingsTapped: () -> Void
    
    // MARK: - UIViewControllerRepresentable
    
    func makeUIViewController(context: Context) -> SettingsViewController {
        let viewController = SettingsViewController()
        
        // Microphone settings - open system Settings
        viewController.onMicrophoneSettingsTapped = {
            openMicrophoneSettings()
        }
        
        // Notification settings - notify parent to show sheet
        viewController.onNotificationSettingsTapped = {
            onNotificationSettingsTapped()
        }
        
        return viewController
    }
    
    func updateUIViewController(_ uiViewController: SettingsViewController, context: Context) {
        // Called when SwiftUI state changes
        // For now, settings are read-only from SwiftUI side
    }
    
    // MARK: - Helper Methods
    
    private func openMicrophoneSettings() {
        guard let settingsURL = URL(string: UIApplication.openSettingsURLString) else {
            return
        }
        
        if UIApplication.shared.canOpenURL(settingsURL) {
            UIApplication.shared.open(settingsURL)
        }
    }
}
