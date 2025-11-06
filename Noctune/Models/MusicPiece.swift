//
//  MusicPiece.swift
//  Noctune
//
//  Created by Georgia Kanellis on 18/9/2025.
//

import Foundation

struct MusicPiece: Identifiable, Codable, Hashable {
    let id: UUID
    let title: String
    let composer: String
    let instrumentId: UUID
    let isCustom: Bool
    let dateCreated: Date
    
    // Optional metadata
    var keySignature: String?
    var timeSignature: String?
    var difficulty: String?
    var notes: String?
    
    // Recordings attached to this piece
    var recordings: [Recording]
    
    init(
        id: UUID = UUID(),
        title: String,
        composer: String,
        instrumentId: UUID,
        isCustom: Bool,
        dateCreated: Date = Date(),
        keySignature: String? = nil,
        timeSignature: String? = nil,
        difficulty: String? = nil,
        notes: String? = nil,
        recordings: [Recording] = []
    ) {
        self.id = id
        self.title = title
        self.composer = composer
        self.instrumentId = instrumentId
        self.isCustom = isCustom
        self.dateCreated = dateCreated
        self.keySignature = keySignature
        self.timeSignature = timeSignature
        self.difficulty = difficulty
        self.notes = notes
        self.recordings = recordings
    }
    
    // For backward compatibility - deprecated property name
    @available(*, deprecated, renamed: "dateCreated")
    var dateAdded: Date {
        dateCreated
    }
    
    // MARK: - Hashable
    
    /// Hash based on id (unique identifier)
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    // MARK: - Equatable
    
    /// Two pieces are equal if they have the same id
    static func == (lhs: MusicPiece, rhs: MusicPiece) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Protocol Conformances

extension MusicPiece: Persistable {
    // Already has id and dateCreated
}

extension MusicPiece: ListDisplayable {
    var displayTitle: String {
        title
    }
    
    var displaySubtitle: String? {
        composer
    }
    
    var displayIcon: String {
        "music.note"
    }
}

extension MusicPiece: DeletableItem {
    var deleteConfirmationTitle: String {
        "Delete '\(title)'?"
    }
    
    var deleteConfirmationMessage: String {
        if recordings.isEmpty {
            return "Are you sure you want to delete this piece?"
        } else {
            return "This piece has \(recordings.count) recording\(recordings.count == 1 ? "" : "s"). Deleting will remove all recordings. This cannot be undone."
        }
    }
    
    var deleteButtonText: String {
        "Delete"
    }
}

extension MusicPiece: SaveableItem {
    var saveSuccessMessage: String {
        "Added '\(title)' to your pieces"
    }
    
    func duplicateCheckKey() -> String {
        // Use combination of title, composer, and instrument to detect duplicates
        return "\(title.lowercased())_\(composer.lowercased())_\(instrumentId.uuidString)"
    }
    
    func canSave(checkingAgainst existingKeys: Set<String>) -> Bool {
        !existingKeys.contains(duplicateCheckKey())
    }
}

extension MusicPiece: AudioContent {
    // recordings property already exists
    // hasRecordings, totalRecordingDuration, recordingCount, recordingCountText
    // come from AudioContent protocol extension
}
