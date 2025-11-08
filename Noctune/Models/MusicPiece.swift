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
    
    var genre: String?
    var subtitle: String?
    var isPopular: Bool?
    var isRecommended: Bool?
    
    // Recordings attached to this piece
    var recordings: [Recording]
    
    var composerEpoch: String?
    var composerBirth: String?
    var composerDeath: String?
    
    var compositionYear: String?
    var key: String?
    var opusNumber: String?
    var instrumentation: String?
    var composerNationality: String?
    
    var firstPerformance: String?
    var firstPublication: String?
    var pieceStyle: String?
    var extraInformation: String?
    var periodDescription: String?
    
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
        
        genre: String? = nil,
        subtitle: String? = nil,
        isPopular: Bool? = nil,
        isRecommended: Bool? = nil,
        
        recordings: [Recording] = [],
        
        composerEpoch: String? = nil,
        composerBirth: String? = nil,
        composerDeath: String? = nil,
        
        compositionYear: String? = nil,
        key: String? = nil,
        opusNumber: String? = nil,
        instrumentation: String? = nil,
        composerNationality: String? = nil,
        
        firstPerformance: String? = nil,
        firstPublication: String? = nil,
        pieceStyle: String? = nil,
        extraInformation: String? = nil,
        periodDescription: String? = nil,
        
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
        
        self.genre = genre
        self.subtitle = subtitle
        self.isPopular = isPopular
        self.isRecommended = isRecommended
        
        self.recordings = recordings
        
        self.composerEpoch = composerEpoch
        self.composerBirth = composerBirth
        self.composerDeath = composerDeath
        
        self.compositionYear = compositionYear
        self.key = key
        self.opusNumber = opusNumber
        self.instrumentation = instrumentation
        self.composerNationality = composerNationality
        
        self.firstPerformance = firstPerformance
        self.firstPublication = firstPublication
        self.pieceStyle = pieceStyle
        self.extraInformation = extraInformation
        self.periodDescription = periodDescription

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

extension MusicPiece {
    var composerLifespan: String? {
        guard let birth = composerBirth, let death = composerDeath else { return nil }
        return "\(birth)–\(death)"
    }
    
    var composerAge: Int? {
        guard let birth = composerBirth, let death = composerDeath,
              let birthYear = Int(birth), let deathYear = Int(death) else { return nil }
        return deathYear - birthYear
    }
    
    var hasRecordings: Bool {
        !recordings.isEmpty
    }
    
    var totalRecordingDuration: TimeInterval {
        recordings.reduce(0) { $0 + $1.duration }
    }
    
    var recordingCount: Int {
        recordings.count
    }
    
    var recordingCountText: String {
        "\(recordingCount) recording\(recordingCount == 1 ? "" : "s")"
    }
}
