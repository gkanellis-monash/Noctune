//
//  AddInstrumentView.swift
//  Noctune
//
//  Created by Georgia Kanellis on 28/8/2025.
//

import SwiftUI

// MARK: - View
struct AddInstrumentView: View {
    @Environment(\.dismiss) var dismiss
    @State private var instrumentName: String = ""
    @State private var selectedIcon: String? = nil
    
    let iconOptions = Instrument.availableIcons
    
    let gridColumns = Array(repeating: GridItem(.flexible(), spacing: 12), count: 5)
    
    // MARK: - Actions
    
    private func saveInstrument() {
        guard !instrumentName.isEmpty, let iconName = selectedIcon else { return }
        
        let newInstrument = Instrument(
            name: instrumentName,
            iconName: iconName
        )
        
        // Uses standardised protocol method
        _ = InstrumentDataManager.shared.add(newInstrument)
        
        print("Saved instrument: \(newInstrument.name)")
        dismiss()
    }
    
    // MARK: - Body
    
    var body: some View {
        NavigationStack {
            ZStack {
                WaveBackgroundStatic()
                    .ignoresSafeArea()
                
                ScrollView {
                    VStack(alignment: .leading, spacing: 24) {
                                                
                        // Instrument Name Input
                        VStack(alignment: .leading, spacing: 8) {
                            CustomTextField(
                                title: "Name:",
                                placeholder: "Add Instrument Name...",
                                text: $instrumentName
                            )
                        }
                        .autocorrectionDisabled(true)
                        .textInputAutocapitalization(.words)
                        .padding(2)
                        
                        // Icon Selection Grid
                        VStack(alignment: .leading, spacing: 8) {
                            Text("Icon:")
                                .foregroundColor(.noctuneOnSurface)
                                .font(.body)
                            
                            LazyVGrid(columns: gridColumns, spacing: 10) {
                                ForEach(iconOptions, id: \.self) { icon in
                                    Button(action: {
                                        selectedIcon = icon
                                    }) {
                                        Image(icon)
                                            .renderingMode(.template)
                                            .resizable()
                                            .scaledToFit()
                                            .padding(15)
                                            .frame(width: 60, height: 60)
                                            .background(
                                                ZStack {
                                                    if selectedIcon == icon {
                                                        Color.noctuneAccent
                                                    } else {
                                                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                                                            .fill(.ultraThinMaterial)
                                                        RoundedRectangle(cornerRadius: 18, style: .continuous)
                                                            .fill(Color.noctuneSurface.opacity(0.6))
                                                    }
                                                }
                                            )
                                            .cornerRadius(18)
                                            .foregroundColor(selectedIcon == icon ? .noctuneOnAccent : .noctuneOnSurface)
                                            .shadow(color: selectedIcon == icon ? Color.noctuneOnLanding.opacity(0.3) : .clear, radius: 4)
                                    }
                                }
                            }
                        }
                        
                        
                        Spacer()
                        
                        // MARK: - Save Button
                        AccentButton(
                            title: "Save Instrument",
                            icon: "checkmark.circle.fill",
                            isDisabled: !canSave,
                            action: saveInstrument
                        )
                        .padding(.top, 8)
                    }
                    .padding()
                }
            }
            .navigationTitle("Add Instrument")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(.noctuneOnSurface)
                            .padding(8)
                    }
                    .foregroundColor(.noctuneOnSurface)
                }
            }
            .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
        }
    }
    
    // MARK: - Computed Properties
    
    private var canSave: Bool {
        return !instrumentName.trimmingCharacters(in: .whitespaces).isEmpty &&
               selectedIcon != nil
    }
}
