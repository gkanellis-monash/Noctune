//
//  MainTabView.swift
//  Noctune
//
//  Created by Georgia Kanellis on 25/8/2025.
//

import SwiftUI

// MARK: - Tab icons enum
enum TabItem: String, CaseIterable {
    case home = "Home"
    case record = "Record"
    case profile = "Profile"
    
    // Icon name when tab is not selected
    var iconName: String {
        switch self {
        case .home:
            return "house"
        case .record:
            return "music.quarternote.3"
        case .profile:
            return "person"
        }
    }
    
    // Icon name when tab is selected
    var selectedIconName: String {
        switch self {
        case .home:
            return "house.fill"
        case .record:
            return "music.quarternote.3"
        case .profile:
            return "person.fill"
        }
    }
    
    // Display title for the tab
    var title: String {
        return self.rawValue
    }
}


struct TabItemView: View {
    let item: TabItem
    let isSelected: Bool
    
    var body: some View {
        VStack {
            Image(systemName: isSelected ? item.selectedIconName : item.iconName)
            Text(item.title)
        }
    }
}

// MARK: - UI setup
private func setupUI() {
    let appearance = UITabBarAppearance()
    
    // Configure background
    appearance.configureWithOpaqueBackground()
    appearance.backgroundColor = UIColor(Color.noctunePrimaryBackground)
    
    // Configure selected item (orange accent)
    appearance.stackedLayoutAppearance.selected.iconColor = UIColor(Color.noctuneAccent)
    appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
        .foregroundColor: UIColor(Color.noctuneAccent)
    ]
    
    // Configure unselected item (muted colors)
    appearance.stackedLayoutAppearance.normal.iconColor = UIColor(Color.noctuneOnSecondary)
    appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
        .foregroundColor: UIColor(Color.noctuneOnSecondary)
    ]
        
    // Apply appearance
    UITabBar.appearance().standardAppearance = appearance
    UITabBar.appearance().scrollEdgeAppearance = appearance

}



// MARK: - View
struct MainTabView: View {
    @State private var selectedTab: TabItem = .home
    var namespace: Namespace.ID
    let instrument: Instrument
    
    private var navigationTitle: String {
        switch selectedTab {
        case .home:
            return "My \(instrument.name) Pieces"
        case .record:
            return "Record for \(instrument.name)"
        case .profile:
            return "Profile"
        }
    }
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // MARK: - Home Tab (My Pieces)
            MyPiecesView(namespace: namespace, instrument: instrument)
                .tabItem {
                    TabItemView(item: .home, isSelected: selectedTab == .home)
                }
                .tag(TabItem.home)
            
            // MARK: - Record Tab
            RecordView(namespace: namespace, instrument: instrument)
                .tabItem {
                    TabItemView(item: .record, isSelected: selectedTab == .record)
                }
                .tag(TabItem.record)
            
            // MARK: - Profile Tab
            ProfileView(namespace: namespace, instrument: instrument)
                .tabItem {
                    TabItemView(item: .profile, isSelected: selectedTab == .profile)
                }
                .tag(TabItem.profile)
        }
        .navigationTitle(navigationTitle)
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarTrailing) {
                NavigationLink(destination: AllPiecesView(instrument: instrument, namespace: namespace)) {
                    Image(systemName: "plus")
                        .foregroundColor(.noctuneOnInfo)
                }
            }
        }
        .onAppear {
            setupUI()
        }
    }
}

struct MainTabViewPreviews: PreviewProvider {
    @Namespace static var previewNamespace
    
    static var previews: some View {
        MainTabView(namespace: previewNamespace, instrument: Instrument(name: "Piano", iconName: "pianokeys"))
    }
}
