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
    
    appearance.configureWithOpaqueBackground()
    appearance.backgroundColor = UIColor(Color.noctunePrimaryBackground)
    
    appearance.stackedLayoutAppearance.selected.iconColor = UIColor(Color.noctuneAccent)
    appearance.stackedLayoutAppearance.selected.titleTextAttributes = [
        .foregroundColor: UIColor(Color.noctuneAccent)
    ]
    
    appearance.stackedLayoutAppearance.normal.iconColor = UIColor(Color.noctuneOnPrimary)
    appearance.stackedLayoutAppearance.normal.titleTextAttributes = [
        .foregroundColor: UIColor(Color.noctuneOnPrimary)
    ]
        
    UITabBar.appearance().standardAppearance = appearance
    UITabBar.appearance().scrollEdgeAppearance = appearance
}

// MARK: - View
struct MainTabView: View {
    @State private var selectedTab: TabItem = .home
    @StateObject private var recordingContext = RecordingContext()
    @State private var homeNavigationID = UUID()
    
    var namespace: Namespace.ID
    let instrument: Instrument
    
    var body: some View {
        TabView(selection: $selectedTab) {
            // MARK: - Home Tab (My Pieces)
            NavigationStack {
                MyPiecesView(
                    namespace: namespace,
                    instrument: instrument,
                    selectedTab: $selectedTab
                )
            }
            
            .tabItem {
                TabItemView(item: .home, isSelected: selectedTab == .home)
            }
            .tag(TabItem.home)
            
            // MARK: - Record Tab
            NavigationView {
                RecordView(
                    namespace: namespace,
                    instrument: instrument,
                    preselectedPiece: recordingContext.preselectedPiece
                )
            }
            .tabItem {
                TabItemView(item: .record, isSelected: selectedTab == .record)
            }
            .tag(TabItem.record)
            
            // MARK: - Profile Tab
            NavigationView {
                ProfileView(namespace: namespace, instrument: instrument)
            }
            .tabItem {
                TabItemView(item: .profile, isSelected: selectedTab == .profile)
            }
            .tag(TabItem.profile)
        }
        .environmentObject(recordingContext)
        .id(selectedTab)
        .onAppear {
            setupUI()
        }
        .onChange(of: selectedTab) { oldTab, newTab in
            if newTab == .home {
                homeNavigationID = UUID()
                print("🏠 Home tapped - navigation stack reset")
            }
            
            // Clear preselection if user manually switches tabs
            // except when coming from PieceDetail, which sets it just before switching
            if newTab == .record && recordingContext.preselectedPiece == nil {
                print("📱 Manually switched to record tab - no preselection")
            } else if newTab != .record && recordingContext.preselectedPiece != nil {
                // User switched away from record tab
                recordingContext.clearPreselection()
                print("🧹 Switched away from record tab - cleared preselection")
            }
        }
    }
}

struct MainTabViewPreviews: PreviewProvider {
    @Namespace static var previewNamespace
    
    static var previews: some View {
        MainTabView(namespace: previewNamespace, instrument: Instrument(name: "Piano", iconName: "pianokeys"))
    }
}
