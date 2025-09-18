//
//  AddInstrumentsView.swift
//  Noctune
//
//  Created by Georgia Kanellis on 28/8/2025.
//

import SwiftUI


struct AddInstrumentView: View {
    @Environment(\.dismiss) var dismiss
    @State private var instrumentName: String = ""
    @State private var selectedIcon: String? = nil

    // will design custom later
    //default is music note
    let iconOptions = [
        "music.note", "pianokeys", "flute", "guitars", "trumpet", "tuningfork", "metronome", "drumsticks", "music.quarternote.3", "guitar", "pianokeys.inverse", "music.note.house", "music.note.list", "waveform", "waveform.path.ecg", "music.mic", "mic.fill", "speaker.wave.3", "airpods", "headphones"
    ]
    
    let gridColumns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 5)
    
    private func saveInstrument() {
        guard !instrumentName.isEmpty, let iconName = selectedIcon else { return }
        
        let newInstrument = Instrument(
            name: instrumentName,
            iconName: iconName
        )
        
        // Save to persistent storage
        InstrumentDataManager.shared.addInstrument(newInstrument)
        
        print("Saved instrument: \(newInstrument.name)")
        dismiss()
    }
    
    
    var body: some View {
        NavigationStack {
            ZStack {
                WaveBackground()
                
                VStack(alignment: .leading, spacing: 24) {
                    
                    VStack(alignment: .leading, spacing: 8) {
                        CustomTextField(
                            title: "Name:",
                            placeholder: "Add Instrument Name...",
                            text: $instrumentName
                        )
                    }
                    .padding(2)
                    
                    
                    VStack(alignment: .leading, spacing: 8) {
                        Text("Icon:")
                            .foregroundColor(.noctuneOnSurface)
                            .font(.body)
                        
                        LazyVGrid(columns: gridColumns, spacing: 10) {
                            ForEach(iconOptions, id: \.self) { icon in
                                Button(action: {
                                    selectedIcon = icon
                                }) {
                                    Image(systemName: icon)
                                        .resizable()
                                        .scaledToFit()
                                        .padding(15)
                                        .frame(width: 60, height: 60)
                                        .background(selectedIcon == icon ? Color.noctuneAccent : Color.noctuneSurface)
                                        .cornerRadius(18)
                                        .foregroundColor(selectedIcon == icon ? .noctuneOnAccent : .noctuneOnSurface)
                                        .shadow(color: selectedIcon == icon ? Color.noctuneOnLanding.opacity(0.3) : .clear, radius: 4)
                                }
                            }
                        }
                    }
                    .padding(5)
                    
                    Spacer()
                    
                    PrimaryButton(
                        title: "Add to My Instruments",
                        action: saveInstrument
                    )
                    .padding(16)
                }
                .padding()
            }
            .navigationTitle("Add Instrument")
            .navigationBarTitleDisplayMode(.inline)
        }
        
    }
    
}


// MARK: - Data Manager
class InstrumentDataManager: ObservableObject {
    static let shared = InstrumentDataManager()
    
    @Published var instruments: [Instrument] = []
    
    private let userDefaultsKey = "SavedInstruments"
    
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



struct AddInstrumentsView_Previews: PreviewProvider {
    static var previews: some View {
        AddInstrumentView()
    }
}
