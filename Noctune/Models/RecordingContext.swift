//
//  RecordingContext.swift
//  Noctune
//
//  Created by Georgia Kanellis on 5/11/2025.
//
//  Shared state for coordinating recording between tabs
//

import SwiftUI

class RecordingContext: ObservableObject {
    @Published var preselectedPiece: MusicPiece?
    
    /// Set a piece to be pre-selected when navigating to record tab
    func setPreselectedPiece(_ piece: MusicPiece) {
        preselectedPiece = piece
    }
    
    /// Clear the preselected piece after it's been used
    func clearPreselection() {
        preselectedPiece = nil
    }
}
