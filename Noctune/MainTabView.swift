//
//  MainTabView.swift
//  Noctune
//
//  Created by Georgia Kanellis on 25/8/2025.
//

import SwiftUI

struct MainTabView: View {
    var body: some View {
        TabView {
            MyInstrumentsView()
                .tabItem {
                    Label("Record", systemImage: "music.note")
                }
        }
    }
}

struct MainTabViewPreviews: PreviewProvider {
    static var previews: some View {
        MainTabView()
    }
}
