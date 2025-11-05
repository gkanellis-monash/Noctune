//
//  APIPiece.swift
//  Noctune
//
//  Created by Georgia Kanellis on 19/9/2025.
//

import Foundation

struct APIPiece: Identifiable, Codable {
    let id: String           // OpenOpus work ID (e.g., "27")
    let title: String        // Main title (e.g., "Symphony no. 4")
    let subtitle: String?    // Additional details (e.g., "in E flat major")
    let genre: String?       // Category (e.g., "Orchestral", "Chamber")
    let popular: String?     // "1" if popular, "0" if not
    let recommended: String? // "1" if recommended, "0" if not
    let composerName: String // NEW: Store composer name directly
    
    /// Computed property: combines title and subtitle for display
    /// Example: "Symphony no. 4\nin E flat major"
    var displayTitle: String {
        if let subtitle = subtitle, !subtitle.isEmpty {
            return "\(title)\n\(subtitle)"
        }
        return title
    }
    
    // Custom initializer to support both old and new usage
    init(
        id: String,
        title: String,
        subtitle: String? = nil,
        genre: String? = nil,
        popular: String? = nil,
        recommended: String? = nil,
        composerName: String = "Unknown Composer"
    ) {
        self.id = id
        self.title = title
        self.subtitle = subtitle
        self.genre = genre
        self.popular = popular
        self.recommended = recommended
        self.composerName = composerName
    }
}
