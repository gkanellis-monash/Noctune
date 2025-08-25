//
//  MyInstruments.swift
//  Noctune
//
//  Created by Georgia Kanellis on 25/8/2025.
//

import SwiftUI

struct MyInstrumentsView: View {
    var body: some View {
        NavigationStack {
            VStack {
                // This is where we'll display the instrument grid
                Text("Instrument grid coming soon")
                    .padding()
            }
            .navigationTitle("My Instruments")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        // navigation action (we’ll connect it next step)
                    }) {
                        Image(systemName: "plus")
                    }
                }
            }
        }
    }
}

struct MyInstrumentsView_Previews: PreviewProvider {
    static var previews: some View {
        MyInstrumentsView()
    }
}
