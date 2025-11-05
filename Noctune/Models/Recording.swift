//
//  Recording.swift
//  Noctune
//
//  Data model for audio recordings
//

import Foundation

struct Recording: Identifiable, Codable, Hashable {
    let id: UUID
    let title: String
    
    // CHANGE 1: Store filename as String instead of URL
    // This is private because external code should use fileURL computed property
    private let filename: String
    
    let duration: TimeInterval
    let dateCreated: Date
    
    // CHANGE 2: Add computed property that builds full URL dynamically
    // This reconstructs the full path using the CURRENT documents directory
    var fileURL: URL {
        // Get the current app's documents directory
        let documentsDirectory = FileManager.default.urls(
            for: .documentDirectory,
            in: .userDomainMask
        )[0]
        
        // Combine with stored filename to get full path
        return documentsDirectory.appendingPathComponent(filename)
    }
    
    // CHANGE 3: Updated initializer - accepts URL but stores filename
    init(
        id: UUID = UUID(),
        title: String,
        fileURL: URL,
        duration: TimeInterval,
        dateCreated: Date = Date()
    ) {
        self.id = id
        self.title = title
        // Extract just the filename from the full URL
        self.filename = fileURL.lastPathComponent
        self.duration = duration
        self.dateCreated = dateCreated
    }
    
    // Backward compatibility initializer
    @available(*, deprecated, renamed: "init(id:title:fileURL:duration:dateCreated:)")
    init(
        id: UUID = UUID(),
        title: String,
        fileURL: URL,
        duration: TimeInterval,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.title = title
        self.filename = fileURL.lastPathComponent
        self.duration = duration
        self.dateCreated = createdAt
    }
    
    // CHANGE 4: Custom Codable implementation
    // This controls what gets saved to UserDefaults
    enum CodingKeys: String, CodingKey {
        case id
        case title
        case filename  // Save filename, not full URL
        case duration
        case dateCreated
    }
    
    // Decode from UserDefaults
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        self.id = try container.decode(UUID.self, forKey: .id)
        self.title = try container.decode(String.self, forKey: .title)
        self.duration = try container.decode(TimeInterval.self, forKey: .duration)
        self.dateCreated = try container.decode(Date.self, forKey: .dateCreated)
        
        // Try to decode filename first (new format)
        // If that fails, try to decode old fileURL format for backward compatibility
        if let filename = try? container.decode(String.self, forKey: .filename) {
            self.filename = filename
        } else {
            // Backward compatibility: Handle old recordings that stored full URL
            let oldURL = try container.decode(URL.self, forKey: .filename)
            self.filename = oldURL.lastPathComponent
        }
    }
    
    // Encode to UserDefaults
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        try container.encode(id, forKey: .id)
        try container.encode(title, forKey: .title)
        try container.encode(filename, forKey: .filename)  // Save just filename
        try container.encode(duration, forKey: .duration)
        try container.encode(dateCreated, forKey: .dateCreated)
    }
}

// MARK: - Protocol Conformances

extension Recording: Persistable {
    // Already has id and dateCreated
}

extension Recording: ListDisplayable {
    var displayTitle: String {
        title
    }
    
    var displaySubtitle: String? {
        formatDuration(duration)
    }
    
    var displayIcon: String {
        "waveform"
    }
    
    private func formatDuration(_ time: TimeInterval) -> String {
        let minutes = Int(time) / 60
        let seconds = Int(time) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}

extension Recording: DeletableItem {
    var deleteConfirmationTitle: String {
        "Delete Recording?"
    }
    
    var deleteConfirmationMessage: String {
        "Are you sure you want to delete '\(title)'? This cannot be undone."
    }
    
    var deleteButtonText: String {
        "Delete"
    }
}
