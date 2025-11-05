//
//  ItemProtocols.swift
//  Noctune
//
//  Created by Georgia Kanellis on 2/11/2025.
//

import Foundation

// MARK: - ListDisplayable Protocol

/// Defines how an item appears in a list
/// Any type that can be shown in a table/list should conform to this
protocol ListDisplayable {
    var id: UUID { get }
    var displayTitle: String { get }
    var displaySubtitle: String? { get }
    var displayIcon: String { get }  // SF Symbol name like "music.note"
}

// MARK: - DeletableItem Protocol

protocol DeletableItem: ListDisplayable {
    var deleteConfirmationTitle: String { get }
    var deleteConfirmationMessage: String { get }
    var deleteButtonText: String { get }
}

// MARK: - SaveableItem Protocol

protocol SaveableItem {
    var saveSuccessMessage: String { get }
    
    func duplicateCheckKey() -> String
    
    func canSave(checkingAgainst existingKeys: Set<String>) -> Bool
}

// MARK: - Persistable Protocol

/// Protocol for types that can be persisted to UserDefaults
protocol Persistable: Codable {
    var id: UUID { get }
    var dateCreated: Date { get }
}

// MARK: - AudioContent Protocol

/// Protocol for types that contain audio recordings
protocol AudioContent {
    var recordings: [Recording] { get set }
}

extension AudioContent {
    /// Check if item has any recordings
    var hasRecordings: Bool {
        !recordings.isEmpty
    }
    
    /// Total duration of all recordings
    var totalRecordingDuration: TimeInterval {
        recordings.reduce(0) { $0 + $1.duration }
    }
    
    /// Count of recordings
    var recordingCount: Int {
        recordings.count
    }
    
    /// Formatted recording count for display
    var recordingCountText: String {
        if recordings.isEmpty {
            return "No recordings"
        } else {
            return "\(recordings.count) recording\(recordings.count == 1 ? "" : "s")"
        }
    }
}

// MARK: - DataManager Protocol

/// Protocol for managers that handle data persistence
protocol DataManager: ObservableObject {
    associatedtype Item: Persistable
    
    var items: [Item] { get set }
    var storageKey: String { get }
    
    func add(_ item: Item) -> Bool
    func delete(_ item: Item)
    func save()
    func load()
}

// MARK: - DataManager Default Implementations

extension DataManager {
    /// Save items to UserDefaults using JSON encoding
    func save() {
        if let encoded = try? JSONEncoder().encode(items) {
            UserDefaults.standard.set(encoded, forKey: storageKey)
            print("💾 Saved \(items.count) items to \(storageKey)")
        } else {
            print("❌ Failed to encode items for \(storageKey)")
        }
    }
    
    /// Load items from UserDefaults using JSON decoding
    func load() {
        if let data = UserDefaults.standard.data(forKey: storageKey),
           let decoded = try? JSONDecoder().decode([Item].self, from: data) {
            items = decoded
            print("📂 Loaded \(items.count) items from \(storageKey)")
        } else {
            print("📂 No existing data for \(storageKey)")
        }
    }
}
