//
//  MyInstruments.swift
//  Noctune
//
//  Created by Georgia Kanellis on 25/8/2025.
//

import SwiftUI

struct MyInstrumentsView: View {
    struct Instrument: Identifiable {
        let id = UUID()
        let name: String
        let iconName: String
        let practiceGoal: String
    }
    
    let instruments: [Instrument] = [
        Instrument(name: "Piano", iconName: "pianokeys", practiceGoal: "30 mins/day"),
        Instrument(name: "Violin", iconName: "music.note", practiceGoal: "20 mins/day"),
        Instrument(name: "Flute", iconName: "music.note", practiceGoal: "15 mins/day")
    ]
    
    
    var body: some View {
        ZStack {
            WaveBackground()
            
            NavigationView {
                ScrollView {
                    VStack(spacing: 16) {
                        ForEach(instruments) { instrument in
                            NavigationLink(destination: InstrumentDetailView(instrument: instrument)) {
                                InstrumentCard(instrument: instrument)
                            }
                        }
                        
                    }
                    .padding()
                }
                .navigationTitle("My Instruments")
                .scrollContentBackground(.hidden)
                .background(Color.clear)
            }
            .background(Color.clear)
            
        }
    }
}

struct MyInstrumentsView_Previews: PreviewProvider {
    static var previews: some View {
        MyInstrumentsView()
    }
}




// MARK: - Placeholder for Instrument Detail View
struct InstrumentDetailView: View {
    let instrument: MyInstrumentsView.Instrument

    var body: some View {
        Text("Details for \(instrument.name)")
    }
}
