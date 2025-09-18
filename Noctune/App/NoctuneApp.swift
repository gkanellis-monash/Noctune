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
    @Namespace private var animationNamespace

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




// firebase integration -> look at lab 5


////
////  NoctuneApp.swift
////  Noctune
////
////  Created by Georgia Kanellis on 25/8/2025.
////
//
//import SwiftUI
//
//@main
//struct NoctuneApp: App {
//    @UIApplicationDelegateAdaptor(AppDelegate.self) var delegate
//    @State private var isLoggedIn = false
//    @Namespace private var animationNamespace
//
//    var body: some Scene {
//        WindowGroup {
//            LoginView(isLoggedIn: $isLoggedIn, namespace: animationNamespace)
//        }
//    }
//}
