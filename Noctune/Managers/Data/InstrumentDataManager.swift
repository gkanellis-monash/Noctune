//
//  InstrumentDataManager.swift
//  Noctune
//
//  Created by Georgia Kanellis on 18/9/2025.
//

import SwiftUI

class InstrumentDataManager: ObservableObject, DataManager {
    // MARK: - DataManager Protocol Conformance
    
    typealias Item = Instrument
    
    let storageKey = "SavedInstruments"
    
    @Published var items: [Instrument] = []
    
    // MARK: - Singleton
    
    static let shared = InstrumentDataManager()
    
    // MARK: - Initialization
    
    private init() {
        load()
    }
    
    // MARK: - DataManager Protocol Methods
    
    /// Add an instrument to the collection
    /// - Returns: true if successful, false if instrument already exists
    func add(_ instrument: Instrument) -> Bool {
        items.append(instrument)
        save()
        print("✅ Added instrument: \(instrument.name)")
        return true
    }
    
    /// Delete an instrument and cascade delete all associated pieces
    func delete(_ instrument: Instrument) {
        // CASCADE DELETE: Remove all pieces for this instrument
        let deletedPieceCount = MusicPieceDataManager.shared.deleteAllPieces(for: instrument.id)
        
        // Remove the instrument itself
        items.removeAll { $0.id == instrument.id }
        save()
        
        print("🗑️ Deleted instrument: \(instrument.name)")
        print("   ↳ Cascade deleted \(deletedPieceCount) piece(s) and their recordings")
    }
}
