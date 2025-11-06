//
//  TuningPicker.swift
//  Noctune
//
//  Created by Georgia Kanellis on 6/11/2025.
//


import SwiftUI

// MARK: - Tuner Mode

enum TunerMode: String, CaseIterable, Hashable {
    case radial = "Radial"
    case tuningFork = "Fork"
}

// Make TunerMode work with SegmentedControl
extension TunerMode: SegmentDisplayable {
    var displayContent: AnyView {
        AnyView(Text(self.rawValue))
    }
}


// MARK: - Octave Wrapper

struct Octave: Hashable, RawRepresentable {
    let value: Int
    
    // Cast Int to String for RawRepresentable
    var rawValue: String {
        return "\(value)"
    }
    
    init(rawValue: String) {
        // Convert String back to Int (with fallback)
        self.value = Int(rawValue) ?? 4  // Default to octave 4 if invalid
    }
    
    init(value: Int) {
        self.value = value
    }
}

extension Octave: SegmentDisplayable {
    var displayContent: AnyView {
        AnyView(Text("\(value)"))
    }
}
