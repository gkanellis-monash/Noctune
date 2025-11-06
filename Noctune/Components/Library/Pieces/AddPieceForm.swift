//
//  AddPieceForm.swift
//  Noctune
//
//  Created by Georgia Kanellis on 7/11/2025.
//


import SwiftUI

struct AddPieceForm: View {
    @Binding var title: String
    @Binding var composer: String
    @Binding var notes: String
    
    let showNotes: Bool
    
    init(
        title: Binding<String>,
        composer: Binding<String>,
        notes: Binding<String> = .constant(""),
        showNotes: Bool = false
    ) {
        self._title = title
        self._composer = composer
        self._notes = notes
        self.showNotes = showNotes
    }
    
    var body: some View {
        VStack(spacing: 12) {
            // Title Field
            CustomTextField(
                title: showNotes ? nil : "Piece Title:",
                placeholder: showNotes ? "Piece Title" : "Add Piece Name...",
                text: $title
            )
            .autocorrectionDisabled(true)
            .textInputAutocapitalization(.words)
            
            // Composer Field
            CustomTextField(
                title: showNotes ? nil : "Composer:",
                placeholder: showNotes ? "Composer" : "Add Composer Name...",
                text: $composer
            )
            .autocorrectionDisabled(true)
            .textInputAutocapitalization(.words)
            
            // Notes Field (optional)
            if showNotes {
                VStack(alignment: .leading, spacing: 8) {
                    ZStack(alignment: .topLeading) {
                        if notes.isEmpty {
                            Text("Notes (optional)")
                                .foregroundColor(.noctuneOnSurface.opacity(0.4))
                                .padding(.horizontal, 16)
                                .padding(.vertical, 12)
                        }
                        
                        TextEditor(text: $notes)
                            .frame(minHeight: 80)
                            .scrollContentBackground(.hidden)
                            .foregroundColor(.noctuneOnSurface)
                            .padding(.horizontal, 12)
                            .padding(.vertical, 8)
                    }
                    .background(
                        RoundedRectangle(cornerRadius: 12)
                            .fill(.ultraThinMaterial)
                            .overlay(
                                RoundedRectangle(cornerRadius: 12)
                                    .fill(Color.noctuneSurface.opacity(0.9))
                            )
                    )
                }
            }
        }
    }
    
    /// Check if form is valid (title and composer not empty)
    var isValid: Bool {
        !title.trimmingCharacters(in: .whitespaces).isEmpty &&
        !composer.trimmingCharacters(in: .whitespaces).isEmpty
    }
}
