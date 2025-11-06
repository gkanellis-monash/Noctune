//
//  Recording.swift
//  Noctune
//

import Foundation

struct Recording: Identifiable, Codable, Persistable, Hashable {
    let id: UUID
    let dateCreated: Date
    var title: String
    var duration: TimeInterval
    
    // Store only the filename, not the full path
    private var filename: String
    
    // Computed property that reconstructs the full URL dynamically
    var fileURL: URL {
        RecordingFileManager.shared.urlForFile(named: filename)
    }
    
    // MARK: - Initialization
    
    init(id: UUID = UUID(), title: String, fileURL: URL, duration: TimeInterval, dateCreated: Date = Date()) {
        self.id = id
        self.title = title
        self.duration = duration
        self.dateCreated = dateCreated
        
        // Extract and store only the filename
        self.filename = fileURL.lastPathComponent
    }
    
    // MARK: - Codable
    
    enum CodingKeys: String, CodingKey {
        case id
        case dateCreated
        case title
        case duration
        case filename
        case fileURL  // Keep for backward compatibility
    }
    
    // Custom encoder - encodes only the filename
    func encode(to encoder: Encoder) throws {
        var container = encoder.container(keyedBy: CodingKeys.self)
        
        try container.encode(id, forKey: .id)
        try container.encode(dateCreated, forKey: .dateCreated)
        try container.encode(title, forKey: .title)
        try container.encode(duration, forKey: .duration)
        try container.encode(filename, forKey: .filename)
    }
    
    // Custom decoder - handles both old and new formats
    init(from decoder: Decoder) throws {
        let container = try decoder.container(keyedBy: CodingKeys.self)
        
        id = try container.decode(UUID.self, forKey: .id)
        dateCreated = try container.decode(Date.self, forKey: .dateCreated)
        title = try container.decode(String.self, forKey: .title)
        duration = try container.decode(TimeInterval.self, forKey: .duration)
        
        // Try to decode filename (new format)
        if let filename = try? container.decode(String.self, forKey: .filename) {
            self.filename = filename
        }
        // Fallback: decode old absolute URL and extract filename
        else if let absoluteURL = try? container.decode(URL.self, forKey: .fileURL) {
            self.filename = absoluteURL.lastPathComponent
            print("⚠️ Migrated recording from absolute path to filename: \(self.filename)")
        }
        else {
            throw DecodingError.dataCorruptedError(
                forKey: .filename,
                in: container,
                debugDescription: "Missing both filename and fileURL"
            )
        }
    }
    
    // MARK: - Hashable
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    // MARK: - Equatable
    
    static func == (lhs: Recording, rhs: Recording) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - DeletableItem Conformance

extension Recording: DeletableItem {
    var deleteConfirmationTitle: String {
        "Delete Recording?"
    }
    
    var deleteConfirmationMessage: String {
        "Are you sure you want to delete '\(title)'? This action cannot be undone."
    }
    
    var deleteButtonText: String {
        "Delete"
    }
    
    // From ListDisplayable
    var displayTitle: String {
        title
    }
    
    var displaySubtitle: String? {
        formatDuration(duration)
    }
    
    var displayIcon: String {
        "waveform"
    }
    
    // MARK: - Helper
    
    private func formatDuration(_ duration: TimeInterval) -> String {
        let minutes = Int(duration) / 60
        let seconds = Int(duration) % 60
        return String(format: "%d:%02d", minutes, seconds)
    }
}
