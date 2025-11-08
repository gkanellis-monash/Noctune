//
//  APIPiece.swift
//  Noctune
//
//  Created by Georgia Kanellis on 19/9/2025.
//

import Foundation

struct APIPiece: Identifiable, Codable {
    let id: String           // IMSLP page title (unique identifier)
    let title: String        // Clean title without composer
    let subtitle: String?    // Additional details (e.g., "in C♯ minor")
    let genre: String?       // Category (e.g., "Sonatas", "Symphonies")
    let popular: String?     // Legacy field (not used with IMSLP)
    let recommended: String? // Legacy field (not used with IMSLP)
    let composerName: String // Composer name
    
    // IMSLP-specific metadata
    let composerBirth: String?
    let composerDeath: String?
    let composerPeriod: String?
    let composerNationality: String?
    let compositionYear: String?
    let key: String?
    let opusNumber: String?
    let instrumentation: [String]?
    let firstPerformance: String?
    let firstPublication: String?
    let pieceStyle: String?
    let extraInformation: String?
    
    
    /// Computed property: combines title and subtitle for display
    var displayTitle: String {
        if let subtitle = subtitle, !subtitle.isEmpty {
            return "\(title)\n\(subtitle)"
        }
        return title
    }
    
    /// Formatted composer lifespan
    var composerLifespan: String? {
        guard let birth = composerBirth, let death = composerDeath else { return nil }
        return "\(birth)–\(death)"
    }
    
    /// Period description with performance practice hints
    var periodDescription: String? {
        guard let period = composerPeriod else { return nil }
        
        switch period {
        case "Baroque":
            return "Baroque Era (1600-1750): Features ornamentation, figured bass, and harpsichord. Play with clarity and rhythmic precision."
        case "Classical":
            return "Classical Era (1750-1820): Emphasizes balance, clarity, and formal structure. Play with elegance and restraint."
        case "Romantic":
            return "Romantic Era (1820-1910): Focuses on emotion and individual expression. Use rubato and dynamic contrast freely."
        case "Modern":
            return "Modern Era (1900-present): Experimental harmonies and techniques. Follow the score carefully for composer's specific intentions."
        case "Renaissance":
            return "Renaissance Era (1400-1600): Polyphonic textures and modal harmony. Play with smooth voice leading."
        case "Medieval":
            return "Medieval Era (500-1400): Early notation and sacred music. Focus on vocal-style phrasing."
        case "Impressionist":
            return "Impressionist Era (1890-1920): Focuses on mood, color, and atmosphere. Use pedal generously and emphasize tone colors."
        default:
            return period
        }
    }
    
    /// Instrumentation as formatted string
    var instrumentationText: String? {
        guard let instruments = instrumentation, !instruments.isEmpty else { return nil }
        return instruments.joined(separator: ", ")
    }
    
    // MARK: - Initializers
    
    init(
        id: String,
        title: String,
        subtitle: String? = nil,
        genre: String? = nil,
        popular: String? = nil,
        recommended: String? = nil,
        composerName: String = "Unknown Composer",
        composerBirth: String? = nil,
        composerDeath: String? = nil,
        composerPeriod: String? = nil,
        composerNationality: String? = nil,
        compositionYear: String? = nil,
        key: String? = nil,
        opusNumber: String? = nil,
        instrumentation: [String]? = nil,
        firstPerformance: String? = nil,
        firstPublication: String? = nil,
        pieceStyle: String? = nil,
        extraInformation: String? = nil,
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.genre = genre
        self.popular = popular
        self.recommended = recommended
        self.composerName = composerName
        self.composerBirth = composerBirth
        self.composerDeath = composerDeath
        self.composerPeriod = composerPeriod
        self.composerNationality = composerNationality
        self.compositionYear = compositionYear
        self.key = key
        self.opusNumber = opusNumber
        self.instrumentation = instrumentation
        self.firstPerformance = firstPerformance
        self.firstPublication = firstPublication
        self.pieceStyle = pieceStyle
        self.extraInformation = extraInformation
    }
}
