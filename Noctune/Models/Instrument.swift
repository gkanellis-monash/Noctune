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
    
    // MARK: - Initialisation
    
    init(name: String, iconName: String) {
        self.id = UUID()
        self.name = name
        self.iconName = iconName
        self.dateCreated = Date()
    }
    
    // MARK: - Available Icons

    static let availableIcons = [
        "music-note-3-svgrepo-com",
        "piano-svgrepo-com",
        "voice-recording-mic-svgrepo-com",
        "guitar-instrument-classic-svgrepo-com",
        "guitar-instrument-electric-svgrepo-com",
        "guitar-instrument-electric-flying-v-svgrepo-com",
        "violin-svgrepo-com",
        "violin-orchestra-svgrepo-com",
        "violin-outline-svgrepo-com",
        "trumpet-svgrepo-com",
        "instrument-jazz-trumpet-band-svgrepo-com",
        "instrument-french-horn-trumpet-orchestra-svgrepo-com",
        "flute-isntrument-play-orchestra-svgrepo-com",
        "clarinet-svgrepo-com",
        "instrument-jazz-sax-saxophone-band-svgrepo-com",
        "trombone-svgrepo-com",
        "instrument-jazz-orchestra-band-trombone-svgrepo-com",
        "drum-kit-drums-rock-set-svgrepo-com",
        "instrument-percussion-triangle-orchestra-svgrepo-com",
        "xylophone-svgrepo-com",
        "xylophone-percussion-instrument-svgrepo-com",
        "ocarina-svgrepo-com",
        "harp-svgrepo-com",
        "instrument-rchestra-harp-svgrepo-com",
        "instrument-africa-svgrepo-com",
        "music-instruments-svgrepo-com",
        "jazz-music-instrument-svgrepo-com",

    ]
}
