//
//  MusicPiece.swift
//  Noctune
//
//  Created by Georgia Kanellis on 18/9/2025.
//

import Foundation

struct MusicPiece: Identifiable, Codable {
    var id = UUID()
    let title: String
    let composer: String
    let instrumentId: UUID
    let isCustom: Bool
    let keySignature: String?
    let timeSignature: String?
    let difficulty: String?
    let notes: String?
    let dateAdded: Date
    
    init(
        title: String,
        composer: String,
        instrumentId: UUID,
        isCustom: Bool = true,
        keySignature: String? = nil,
        timeSignature: String? = nil,
        difficulty: String? = nil,
        notes: String? = nil
    ) {
        self.title = title
        self.composer = composer
        self.instrumentId = instrumentId
        self.isCustom = isCustom
        self.keySignature = keySignature
        self.timeSignature = timeSignature
        self.difficulty = difficulty
        self.notes = notes
        self.dateAdded = Date()
    }
    
}
