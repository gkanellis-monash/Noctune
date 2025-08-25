//
//  NoctuneApp.swift
//  Noctune
//
//  Created by Georgia Kanellis on 25/8/2025.
//

import SwiftUI

@main
struct NoctuneApp: App {
    @State private var isLoggedIn = false

    var body: some Scene {
        WindowGroup {
            if isLoggedIn {
                MyInstrumentsView()
            } else {
                LoginView(isLoggedIn: $isLoggedIn)
            }
        }
    }
}
