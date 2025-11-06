//
//  MyInstrumentsView.swift
//  Noctune
//
//  Created by Georgia Kanellis on 25/8/2025.
//

import SwiftUI

// MARK: - View
struct MyInstrumentsView: View {
    var namespace: Namespace.ID
    @State private var showingAddInstrument = false
    @State private var selectedInstrument: Instrument?
    @State private var showingShakeDeleteAlert = false
    
    // ✅ CHANGED: Now accesses .items property (protocol standard)
    @StateObject private var instrumentManager = InstrumentDataManager.shared
    
    // 3-column grid layout
    let columns = [
        GridItem(.flexible()),
        GridItem(.flexible()),
        GridItem(.flexible())
    ]
    
    // MARK: - Body
    
    var body: some View {
        NavigationView {
            ZStack {
                WaveBackgroundStatic()
                
                ScrollView {
                    // ✅ CHANGED: Uses .items instead of .instruments
                    if instrumentManager.items.isEmpty {
                        // Empty state when no instruments saved
                        VStack(spacing: 20) {
                            Image(systemName: "music.note")
                                .font(.system(size: 50))
                                .foregroundColor(.noctuneOnSurface)
                            
                            Text("No instruments yet")
                                .font(.title2)
                                .fontWeight(.medium)
                                .foregroundColor(.noctuneOnSurface)
                            
                            Text("Add your first instrument to get started")
                                .font(.body)
                                .foregroundColor(.noctuneOnSurface.opacity(0.7))
                                .multilineTextAlignment(.center)
                        }
                        .padding(.top, 100)
                    } else {
                        // Show saved instruments
                        // ✅ CHANGED: Uses .items instead of .instruments
                        LazyVGrid(columns: columns, spacing: 16) {
                            ForEach(instrumentManager.items) { instrument in
                                InstrumentCardWithMenu(
                                    namespace: namespace,
                                    instrument: instrument,
                                    // ✅ CHANGED: Uses .delete() instead of .deleteInstrument()
                                    onDelete: { instrumentManager.delete(instrument) },
                                    onSelect: {
                                        selectedInstrument = instrument
                                    }
                                )
                            }
                            .padding()
                        }
                        .padding()
                    }
                }
                .navigationTitle("My Instruments")
                .navigationBarTitleDisplayMode(.inline)
                .toolbar {
                    ToolbarItem(placement: .navigationBarTrailing) {
                        Button(action: {
                            showingAddInstrument = true
                        }) {
                            Image(systemName: "plus")
                                .foregroundColor(.noctuneOnInfo)
                        }
                    }
                }
                .background(Color.clear)
                .scrollContentBackground(.hidden)
                .background(Color.clear)
                .sheet(isPresented: $showingAddInstrument) {
                    AddInstrumentView()
                }
            }
        }
        .fullScreenCover(item: $selectedInstrument) { instrument in
            MainTabView(namespace: namespace, instrument: instrument)
        }
        .onShake {
            print("🪇 Shaking: Time to delete ALL instruments!")
            // ✅ CHANGED: Uses .items instead of .instruments
            if !instrumentManager.items.isEmpty {
                showingShakeDeleteAlert = true
            }
        }
        .alert("Delete Everything?", isPresented: $showingShakeDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete All", role: .destructive) {
                deleteAllInstruments()
            }
        } message: {
            // ✅ CHANGED: Uses .items instead of .instruments
            Text("This will permanently delete all \(instrumentManager.items.count) instrument\(instrumentManager.items.count == 1 ? "" : "s"), their pieces, and all recordings. This action cannot be undone.")
        }
    }
    
    // MARK: - Actions
    
    private func deleteAllInstruments() {
        // ✅ CHANGED: Uses .items instead of .instruments
        let instrumentsToDelete = instrumentManager.items
        
        withAnimation {
            for instrument in instrumentsToDelete {
                // ✅ CHANGED: Uses .delete() instead of .deleteInstrument()
                instrumentManager.delete(instrument)
                print("✅ Deleted instrument: \(instrument.name)")
            }
        }
        
        print("🗑️ Shake deleted ALL \(instrumentsToDelete.count) instruments")
    }
}

// MARK: - Instrument Card with Menu
struct InstrumentCardWithMenu: View {
    var namespace: Namespace.ID
    let instrument: Instrument
    let onDelete: () -> Void
    let onSelect: () -> Void
    @State private var showingDeleteAlert = false
    
    var body: some View {
        Button(action: onSelect) {
            InstrumentCard(instrument: instrument)
        }
        .buttonStyle(.plain)
        .contextMenu {
            Button("Delete", role: .destructive) {
                showingDeleteAlert = true
            }
        }
        .alert("Delete Instrument", isPresented: $showingDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete", role: .destructive) {
                onDelete()
            }
        } message: {
            Text("Are you sure you want to delete \(instrument.name)? This action cannot be undone.")
        }
    }
}

// MARK: - Preview

struct MyInstrumentsView_Previews: PreviewProvider {
    @Namespace static var previewNamespace

    static var previews: some View {
        MyInstrumentsView(namespace: previewNamespace)
    }
}

// MARK: - Placeholder for Instrument Detail View
struct InstrumentDetailView: View {
    var namespace: Namespace.ID
    let instrument: Instrument

    var body: some View {
        Text("Details for \(instrument.name)")
    }
}
