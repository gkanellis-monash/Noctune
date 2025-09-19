//
//  Instrument.swift
//  Noctune
//
//  Created by Georgia Kanellis on 30/8/2025.
//

import Foundation

struct Instrument: Identifiable, Codable {
    var id = UUID()
    let name: String
    let iconName: String
    let dateAdded: Date
    
    init(name: String, iconName: String) {
        self.name = name
        self.iconName = iconName
        self.dateAdded = Date()
    }
}
