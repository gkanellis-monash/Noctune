//
//  MusicPieceDataManager.swift
//  Noctune
//
//  Created by Georgia Kanellis on 18/9/2025.

import SwiftUI

class MusicPieceDataManager: ObservableObject, DataManager {
    typealias Item = MusicPiece
    
    // MARK: - Singleton
    
    static let shared = MusicPieceDataManager()
    
    // MARK: - Published Properties
    
    @Published var items: [MusicPiece] = []
    
    // MARK: - DataManager Protocol
    
    let storageKey = "SavedMusicPieces"
    
    // MARK: - Initialization
    
    private init() {
        load()
    }
    
    // MARK: - Public Methods
    
    /// Add a piece if it doesn't already exist
    func add(_ piece: MusicPiece) -> Bool {
        // Build set of existing duplicate check keys
        let existingKeys = Set(items.map { $0.duplicateCheckKey() })
        
        // Use SaveableItem protocol to check if piece can be saved
        guard piece.canSave(checkingAgainst: existingKeys) else {
            print("⚠️ Piece already exists: \(piece.title)")
            return false
        }
        
        items.append(piece)
        save()
        print("✅ \(piece.saveSuccessMessage)")
        return true
    }
    
    /// Delete a piece
    func delete(_ piece: MusicPiece) {
        // Delete all associated recording files
        for recording in piece.recordings {
            deleteRecordingFile(at: recording.fileURL)
        }
        
        items.removeAll { $0.id == piece.id }
        save()
        print("🗑️ Deleted piece: \(piece.title)")
    }
    
    /// Get all pieces for a specific instrument
    func getPieces(for instrumentId: UUID) -> [MusicPiece] {
        items.filter { $0.instrumentId == instrumentId }
    }
    
    /// Add a recording to a specific piece
    func addRecording(_ recording: Recording, to piece: MusicPiece) -> Bool {
        guard let index = items.firstIndex(where: { $0.id == piece.id }) else {
            print("❌ Piece not found: \(piece.title)")
            return false
        }
        
        items[index].recordings.append(recording)
        save()
        
        print("✅ Recording added to piece: \(piece.title)")
        print("   Total recordings: \(items[index].recordings.count)")
        return true
    }
    
    /// Delete a recording from a piece
    func deleteRecording(_ recording: Recording, from piece: MusicPiece) -> Bool {
        guard let index = items.firstIndex(where: { $0.id == piece.id }) else {
            print("❌ Piece not found")
            return false
        }
        
        // Remove from array
        items[index].recordings.removeAll { $0.id == recording.id }
        
        // Delete file
        deleteRecordingFile(at: recording.fileURL)
        
        save()
        print("🗑️ Recording deleted from piece: \(piece.title)")
        return true
    }
    
    /// Create piece from API data
    func addAPIPiece(_ apiPiece: APIPiece, to instrumentId: UUID) -> Bool {
        let newPiece = MusicPiece(
            title: apiPiece.title,
            composer: apiPiece.composerName,
            instrumentId: instrumentId,
            isCustom: false
        )
        
        return add(newPiece)
    }
    
    // MARK: - Private Helpers
    
    /// Delete a recording file from disk
    private func deleteRecordingFile(at url: URL) {
        do {
            try FileManager.default.removeItem(at: url)
            print("🗑️ Deleted file: \(url.lastPathComponent)")
        } catch {
            print("⚠️ Failed to delete file: \(error.localizedDescription)")
        }
    }
}

// MARK: - Computed Properties

extension MusicPieceDataManager {
    /// Convenience accessor for pieces (matches old API)
    var pieces: [MusicPiece] {
        get { items }
        set { items = newValue }
    }
    
    /// Convenience method (matches old API)
    func deletePiece(_ piece: MusicPiece) {
        delete(piece)
    }
    
    /// Convenience method (matches old API)
    func addPiece(_ piece: MusicPiece) -> Bool {
        add(piece)
    }
}
