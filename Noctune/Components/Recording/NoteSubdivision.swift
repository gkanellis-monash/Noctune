//
//  NoteSubdivision.swift
//  Noctune
//
//  Created by Georgia Kanellis on 6/11/2025.
//

import SwiftUI

enum NoteSubdivision: String, CaseIterable, Identifiable {
    case crotchet = "Crotchet"
    case quaver = "Quaver"
    case triplet = "Triplet"
    case semiquaver = "Semiquaver"
    
    var id: String { rawValue }
    
    var assetName: String {
        switch self {
        case .crotchet: return "crotchet"
        case .quaver: return "quaver"
        case .triplet: return "triplet"
        case .semiquaver: return "semiquaver"
        }
    }
    
    // Beam count for visual reference
    var beamCount: Int {
        switch self {
        case .crotchet: return 0
        case .quaver: return 1
        case .triplet: return 1
        case .semiquaver: return 2
        }
    }
}

// Conform to SegmentDisplayable
extension NoteSubdivision: SegmentDisplayable {
    var displayContent: AnyView {
        AnyView(
            Image(assetName)
                .resizable()
                .renderingMode(.template)
                .scaledToFit()
                .frame(height: 24)
        )
    }
}
