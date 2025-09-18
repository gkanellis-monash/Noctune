//
//  MainTabView.swift
//  Noctune
//
//  Created by Georgia Kanellis on 25/8/2025.
//

import SwiftUI

enum TabItem: String, CaseIterable {
    case home = "Home"
    case record = "Record"
    case profile = "Profile"
    
    //  Icon name when tab is not selected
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


struct MainTabView: View {
    @State private var selectedTab: TabItem = .home
    var namespace: Namespace.ID
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // MARK: - Home Tab (My Pieces)
            MyPiecesView(namespace: namespace)
                .tabItem {
                    TabItemView(item: .home, isSelected: selectedTab == .home)
                }
                .tag(TabItem.home)
            
            // MARK: - Record Tab
            RecordView(namespace: namespace)
                .tabItem {
                    TabItemView(item: .record, isSelected: selectedTab == .record)
                }
                .tag(TabItem.record)
            
            // MARK: - Profile Tab
            ProfileView(namespace: namespace)
                .tabItem {
                    TabItemView(item: .profile, isSelected: selectedTab == .profile)
                }
                .tag(TabItem.profile)
        }
        .onAppear {
            setupUI()
        }
    }
}

struct MainTabViewPreviews: PreviewProvider {
    @Namespace static var previewNamespace
    
    static var previews: some View {
        MainTabView(namespace: previewNamespace)
    }
}
