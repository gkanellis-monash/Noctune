//
//  AllPiecesView.swift
//  Noctune
//
//  Created by Georgia Kanellis on 19/9/2025.
//

import SwiftUI

struct AllPiecesView: View {
    let instrument: Instrument
    var namespace: Namespace.ID
    @Environment(\.dismiss) var dismiss
    
    // MARK: - State Variables
    @State private var searchText = ""
    @State private var apiPieces: [APIPiece] = []
    @State private var isLoading = false
    @State private var errorMessage: String?
    @State private var showingDuplicateAlert = false
    @State private var duplicatePieceName = ""
    
    @StateObject private var pieceDataManager = MusicPieceDataManager.shared
    
    // MARK: - Body
    var body: some View {
            ZStack {
                WaveBackgroundStatic()
                
                VStack(spacing: 20) {
                    // Search Bar
                    SearchBar(searchText: $searchText)
                        .padding(.horizontal)
                        .onChange(of: searchText) { newValue in
                            // Search pieces when user types
                            Task {
                                await searchPieces(query: newValue)
                            }
                        }
                    
                    // Error Message
                    if let error = errorMessage {
                        Text(error)
                            .foregroundColor(.red)
                            .font(.caption)
                            .padding(.horizontal)
                            .padding(.vertical, 8)
                            .background(Color.red.opacity(0.1))
                            .cornerRadius(8)
                            .padding(.horizontal)
                    }
                    
                    // Add Custom Piece Button
                    NavigationLink(destination: AddCustomPieceView(namespace: namespace, instrument: instrument)) {
                        Text("Add Custom Piece")
                            .fontWeight(.semibold)
                            .foregroundColor(.noctuneOnAccent)
                            .frame(maxWidth: .infinity)
                            .padding()
                            .background(Color.noctuneAccent)
                            .cornerRadius(25)
                    }
                    .padding(.horizontal)
                    
                    // Content Area
                    ScrollView {
                        if isLoading {
                            // Loading state
                            VStack(spacing: 12) {
                                ProgressView()
                                Text("Searching pieces...")
                                    .foregroundColor(.noctuneOnSurface.opacity(0.7))
                            }
                            .padding(.top, 40)
                            
                        } else if !apiPieces.isEmpty {
                            // Show search results
                            LazyVStack(spacing: 12) {
                                ForEach(apiPieces) { piece in
                                    // Navigate to detail view instead of adding immediately
                                    NavigationLink(destination: AddSpecificPieceView(
                                        piece: piece,
                                        instrument: instrument,
                                        namespace: namespace
                                    )) {
                                        APIPieceTableCell(piece: piece, onAdd: {})
                                    }
                                    .buttonStyle(.plain)
                                }
                            }
                            .padding(.horizontal)
                            
                        } else if !searchText.isEmpty {
                            // No results found
                            VStack(spacing: 12) {
                                Image(systemName: "magnifyingglass")
                                    .font(.system(size: 40))
                                    .foregroundColor(.noctuneOnSurface.opacity(0.5))
                                Text("No pieces found")
                                    .font(.headline)
                                    .foregroundColor(.noctuneOnSurface)
                                Text("Try searching for:\n'Sonata', 'Concerto', or 'Prelude'")
                                    .font(.caption)
                                    .foregroundColor(.noctuneOnSurface.opacity(0.7))
                                    .multilineTextAlignment(.center)
                                Text("Tip: Use formal names, not nicknames")
                                    .font(.caption2)
                                    .foregroundColor(.noctuneOnSurface.opacity(0.5))
                                    .italic()
                            }
                            .padding()
                            
                        } else {
                            // Initial state (empty search)
                            VStack(spacing: 12) {
                                Image(systemName: "music.note.list")
                                    .font(.system(size: 40))
                                    .foregroundColor(.noctuneOnSurface.opacity(0.5))
                                Text("Search for a piece")
                                    .font(.headline)
                                    .foregroundColor(.noctuneOnSurface)
                                Text("Try 'Sonata', 'Concerto', or 'Prelude'")
                                    .font(.caption)
                                    .foregroundColor(.noctuneOnSurface.opacity(0.7))
                                    .multilineTextAlignment(.center)
                                Text("Tip: Use formal names, not nicknames")
                                    .font(.caption2)
                                    .foregroundColor(.noctuneOnSurface.opacity(0.5))
                                    .italic()
                            }
                            .padding(.top, 40)
                        }
                    }
                    
                    Spacer()
                }
            }
            .navigationTitle("Add Pieces")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar(.visible, for: .tabBar)
            .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
    }
    
    // MARK: - API Methods
    
    /// Search for pieces globally across popular composers
    private func searchPieces(query: String) async {
        // Clear results if search is empty
        guard !query.isEmpty else {
            apiPieces = []
            errorMessage = nil
            return
        }
        
        // Minimum 2 characters to search (reduces unnecessary API calls)
        guard query.count >= 2 else {
            return
        }
        
        isLoading = true
        errorMessage = nil
        
        do {
            // Call the new global search method
            let results = try await OpenOpusService.shared.searchPiecesGlobally(query: query)
            apiPieces = results
            
            // Show message if no results
            if results.isEmpty {
                errorMessage = "No pieces found matching '\(query)'"
            }
        } catch {
            // Handle errors
            errorMessage = "Search failed: \(error.localizedDescription)"
            apiPieces = []
        }
        
        isLoading = false
    }
}

// MARK: - Preview
struct AllPiecesView_Previews: PreviewProvider {
    @Namespace static var previewNamespace
    
    static var previews: some View {
        AllPiecesView(
            instrument: Instrument(name: "Piano", iconName: "pianokeys"),
            namespace: previewNamespace
        )
    }
}
