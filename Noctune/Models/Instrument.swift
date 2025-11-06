//
//  Instrument.swift
//  Noctune
//
//  Created by Georgia Kanellis on 30/8/2025.
//

import Foundation

struct Instrument: Identifiable, Codable, Persistable {
    // MARK: - Persistable Protocol Requirements
    
    let id: UUID
    let dateCreated: Date
    
    // MARK: - Instrument Properties
    
    let name: String
    let iconName: String
    
    // MARK: - Initialization
    
    init(name: String, iconName: String) {
        self.id = UUID()
        self.name = name
        self.iconName = iconName
        self.dateCreated = Date()
    }
}
