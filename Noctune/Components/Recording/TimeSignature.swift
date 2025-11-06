//
//  TimeSignature.swift
//  Noctune
//
//  Created by Georgia Kanellis on 6/11/2025.
//

import Foundation

struct TimeSignature: Hashable, Identifiable {
    let beatsPerMeasure: Int  // Numerator (top number)
    let noteValue: Int        // Denominator (bottom number)
    
    var id: String { "\(beatsPerMeasure)/\(noteValue)" }
    
    var displayString: String {
        "\(beatsPerMeasure)/\(noteValue)"
    }
    
    // Valid values for numerator and denominator
    static let validNumerators = Array(2...16)
    static let validDenominators = [2, 4, 8, 16]
    
    // Initialize from string (e.g., "4/4")
    init?(from string: String) {
        let components = string.split(separator: "/")
        guard components.count == 2,
              let beats = Int(components[0]),
              let value = Int(components[1]) else {
            return nil
        }
        self.beatsPerMeasure = beats
        self.noteValue = value
    }
    
    init(beatsPerMeasure: Int, noteValue: Int) {
        self.beatsPerMeasure = beatsPerMeasure
        self.noteValue = noteValue
    }
}
