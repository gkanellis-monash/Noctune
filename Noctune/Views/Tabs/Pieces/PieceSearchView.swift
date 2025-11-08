//
//  PieceSearchView.swift
//  Noctune
//
//  Created by Georgia Kanellis on 8/11/2025.
//  Search interface for IMSLP pieces
//

import SwiftUI

struct PieceSearchView: View {
    let instrument: Instrument
    var namespace: Namespace.ID
    
    @Environment(\.dismiss) var dismiss
    @State private var searchText = ""
    @State private var searchResults: [SearchResult] = []
    @State private var isSearching = false
    @State private var errorMessage: String?
    
    // Debounce timer
    @State private var searchTask: Task<Void, Never>?
    
    var body: some View {
        ZStack {
            WaveBackgroundStatic()
            
            VStack(spacing: 0) {
                // MARK: - Search Bar
                HStack {
                    
                    Image(systemName: "magnifyingglass")
                        .foregroundColor(.noctuneOnSurface.opacity(0.5))
                    
                    TextField("Search for a piece...", text: $searchText)
                        .foregroundColor(.noctuneOnSurface)
                        .autocorrectionDisabled()
                        .textInputAutocapitalization(.words)
                        .onChange(of: searchText) { oldValue, newValue in
                            performSearch(query: newValue)
                        }
                    

                    
                    if !searchText.isEmpty {
                        Button {
                            searchText = ""
                            searchResults = []
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                                .foregroundColor(.noctuneOnSurface.opacity(0.5))
                        }
                    }
                }
                .padding()
                .background(Color.noctuneSurface)
                .cornerRadius(24)
                .padding()
                
                

                // MARK: - Add Custom Piece Button
                NavigationLink(
                    destination: AddCustomPieceView(
                                            namespace: namespace,
                                            instrument: instrument
                    )
                ) {
                    Text("Add Custom Piece")
                        .fontWeight(.semibold)
                        .foregroundColor(.noctuneOnAccent)
                        .frame(maxWidth: .infinity)
                        .padding()
                        .background(Color.noctuneAccent)
                        .cornerRadius(25)
                }
                .padding()
                
                Spacer()
                
                // MARK: - Results List
                if isSearching {
                    ProgressView()
                        .padding()
                    Spacer()
                } else if let error = errorMessage {
                    VStack(spacing: 16) {
                        Image(systemName: "exclamationmark.triangle")
                            .font(.system(size: 48))
                            .foregroundColor(.noctuneOnSurface.opacity(0.5))
                        
                        Text(error)
                            .foregroundColor(.noctuneOnSurface.opacity(0.7))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .padding()
                    Spacer()
                } else if searchResults.isEmpty && !searchText.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "music.note.list")
                            .font(.system(size: 48))
                            .foregroundColor(.noctuneOnSurface.opacity(0.5))
                        
                        Text("No pieces found")
                            .foregroundColor(.noctuneOnSurface.opacity(0.7))
                        
                        Text("Try a different search term")
                            .font(.caption)
                            .foregroundColor(.noctuneOnSurface.opacity(0.5))
                    }
                    .padding()
                    Spacer()
                } else if searchResults.isEmpty {
                    VStack(spacing: 16) {
                        Image(systemName: "magnifyingglass")
                            .font(.system(size: 48))
                            .foregroundColor(.noctuneOnSurface.opacity(0.5))
                        
                        Text("Search IMSLP")
                            .font(.title3)
                            .foregroundColor(.noctuneOnSurface.opacity(0.7))
                        
                        Text("Enter a piece title, composer, or keyword")
                            .font(.caption)
                            .foregroundColor(.noctuneOnSurface.opacity(0.5))
                            .multilineTextAlignment(.center)
                            .padding(.horizontal)
                    }
                    .padding()
                    Spacer()
                } else {
                    ScrollView {
                        LazyVStack(spacing: 12) {
                            ForEach(searchResults) { result in
                                NavigationLink {
                                    PieceDetailLoadingView(
                                        searchResult: result,
                                        instrument: instrument,
                                        namespace: namespace
                                    )
                                } label: {
                                    SearchResultRow(result: result)
                                }
                                .buttonStyle(.plain)
                            }
                        }
                        .padding()
                    }
                }
            }
        }
        .navigationTitle("Add Piece")
        .navigationBarTitleDisplayMode(.inline)
    }
    
    // MARK: - Search Logic
    
    private func performSearch(query: String) {
        // Cancel previous search
        searchTask?.cancel()
        
        // Clear error
        errorMessage = nil
        
        // Debounce: wait 0.5s after user stops typing
        searchTask = Task {
            do {
                try await Task.sleep(nanoseconds: 500_000_000)
                
                guard !Task.isCancelled else { return }
                
                await MainActor.run {
                    isSearching = true
                }
                
                let results = try await IMSLPService.shared.searchPieces(query: query, limit: 20)
                
                guard !Task.isCancelled else { return }
                
                await MainActor.run {
                    self.searchResults = results
                    self.isSearching = false
                }
            } catch {
                guard !Task.isCancelled else { return }
                
                await MainActor.run {
                    self.errorMessage = error.localizedDescription
                    self.isSearching = false
                }
            }
        }
    }
}

// MARK: - Search Result Row

struct SearchResultRow: View {
    let result: SearchResult
    
    var body: some View {
        HStack {
            Image(systemName: "music.note")
                .font(.title3)
                .foregroundColor(.noctuneOnLanding)
                .frame(width: 40, height: 40)
                .background(Color.noctuneOnLanding.opacity(0.1))
                .cornerRadius(10)
            
            VStack(alignment: .leading, spacing: 4) {
                Text(extractTitle(from: result.pageTitle))
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundColor(.noctuneOnSurface)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                
                if let composer = extractComposer(from: result.pageTitle) {
                    Text(composer)
                        .font(.subheadline)
                        .foregroundColor(.noctuneOnSurface.opacity(0.7))
                        .lineLimit(1)
                }
            }
            
            Spacer()
            
            Image(systemName: "chevron.right")
                .font(.caption)
                .foregroundColor(.noctuneOnSurface.opacity(0.3))
        }
        .padding()
        .background(
            ZStack {
               RoundedRectangle(cornerRadius: 24, style: .continuous)
                   .fill(.ultraThinMaterial)
               RoundedRectangle(cornerRadius: 24, style: .continuous)
                   .fill(Color.noctuneSurface.opacity(0.9))
           }
        )
    }
    
    private func extractTitle(from pageTitle: String) -> String {
        if let parenIndex = pageTitle.lastIndex(of: "(") {
            return String(pageTitle[..<parenIndex]).trimmingCharacters(in: .whitespaces)
        }
        return pageTitle
    }
    
    private func extractComposer(from pageTitle: String) -> String? {
        guard let start = pageTitle.lastIndex(of: "("),
              let end = pageTitle.lastIndex(of: ")") else {
            return nil
        }
        return String(pageTitle[pageTitle.index(after: start)..<end])
    }
}

// MARK: - Loading View

struct PieceDetailLoadingView: View {
    let searchResult: SearchResult
    let instrument: Instrument
    var namespace: Namespace.ID
    
    @State private var apiPiece: APIPiece?
    @State private var isLoading = true
    @State private var errorMessage: String?
    
    var body: some View {
        ZStack {
            WaveBackgroundStatic()
            
            if isLoading {
                VStack(spacing: 16) {
                    ProgressView()
                    Text("Loading piece details...")
                        .foregroundColor(.noctuneOnSurface.opacity(0.7))
                }
            } else if let error = errorMessage {
                VStack(spacing: 16) {
                    Image(systemName: "exclamationmark.triangle")
                        .font(.system(size: 48))
                        .foregroundColor(.noctuneDanger)
                    
                    Text("Failed to load piece")
                        .font(.headline)
                        .foregroundColor(.noctuneOnSurface)
                    
                    Text(error)
                        .font(.caption)
                        .foregroundColor(.noctuneOnSurface.opacity(0.7))
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)
                }
                .padding()
            } else if let piece = apiPiece {
                AddSpecificPieceView(
                    piece: piece,
                    instrument: instrument,
                    namespace: namespace
                )
            }
        }
        .navigationTitle("Loading...")
        .navigationBarTitleDisplayMode(.inline)
        .task {
            await loadPieceMetadata()
        }
    }
    
    private func loadPieceMetadata() async {
        do {
            let piece = try await IMSLPService.shared.getPieceMetadata(pageTitle: searchResult.pageTitle)
            
            await MainActor.run {
                self.apiPiece = piece
                self.isLoading = false
            }
        } catch {
            await MainActor.run {
                self.errorMessage = error.localizedDescription
                self.isLoading = false
            }
        }
    }
}
