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
        
        DataCleanupUtility.cleanupOrphanedRecordings(dryRun: false)
        DataCleanupUtility.getStorageStats()

        // Pre-warm expensive systems for better perceived performance
        AppPrewarmingUtility.prewarmAllSystems()
        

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
