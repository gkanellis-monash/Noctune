//
//  InstrumentDataManager.swift
//  Noctune
//
//  Created by Georgia Kanellis on 18/9/2025.
//

import SwiftUI

class InstrumentDataManager: ObservableObject {
    static let shared = InstrumentDataManager()
    private let userDefaultsKey = "SavedInstruments"
    
    @Published var instruments: [Instrument] = []
    

    init() {
        loadInstruments()
    }
    
    func addInstrument(_ instrument: Instrument) {
        instruments.append(instrument)
        saveInstruments()
    }
    
    func deleteInstrument(_ instrument: Instrument) {
        instruments.removeAll { $0.id == instrument.id }
        saveInstruments()
    }
    
    private func saveInstruments() {
        if let encoded = try? JSONEncoder().encode(instruments) {
            UserDefaults.standard.set(encoded, forKey: userDefaultsKey)
        }
    }
    
    private func loadInstruments() {
        if let data = UserDefaults.standard.data(forKey: userDefaultsKey),
           let decoded = try? JSONDecoder().decode([Instrument].self, from: data) {
            instruments = decoded
        }
    }
}
