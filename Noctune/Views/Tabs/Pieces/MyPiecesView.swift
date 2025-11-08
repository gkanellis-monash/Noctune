//
//  MyPiecesView.swift
//  Noctune
//

import SwiftUI

struct MyPiecesView: View {
    var namespace: Namespace.ID
    
    @StateObject private var pieceDataManager = MusicPieceDataManager.shared
    @Environment(\.dismiss) var dismiss
    
    let instrument: Instrument
    
    @Binding var selectedTab: TabItem
    @EnvironmentObject var recordingContext: RecordingContext
    
    // State for delete confirmation
    @State private var itemToDelete: (any DeletableItem)?
    @State private var showingDeleteAlert = false
    @State private var showingShakeDeleteAlert = false
    
    
    // State for navigation
    @State private var selectedPiece: MusicPiece?
    
    private var instrumentPieces: [MusicPiece] {
        pieceDataManager.pieces.filter { $0.instrumentId == instrument.id }
    }
    
    var body: some View {
        ZStack {
            WaveBackgroundStatic()
            
            if instrumentPieces.isEmpty {
                // Empty state
                VStack(spacing: 20) {
                    Image(systemName: "music.note")
                        .font(.system(size: 50))
                        .foregroundColor(.noctuneOnSurface.opacity(0.5))
                    
                    Text("No pieces yet")
                        .font(.title2)
                        .fontWeight(.medium)
                        .foregroundColor(.noctuneOnSurface)
                    
                    Text("Add your first piece to start practicing")
                        .font(.body)
                        .foregroundColor(.noctuneOnSurface.opacity(0.7))
                        .multilineTextAlignment(.center)
                }
            } else {
                // Use List with manual navigation
                List {
                    ForEach(instrumentPieces) { piece in
                        ZStack {
                            // Hidden NavigationLink for navigation functionality
                            NavigationLink(
                                destination: PieceDetailView(
                                    piece: piece,
                                    instrument: instrument,
                                    selectedTab: $selectedTab
                                ),
                                tag: piece,
                                selection: $selectedPiece
                            ) {
                                EmptyView()
                            }
                            .opacity(0)
                            
                            // Visible cell with chevron inside
                            GenericTableCell(
                                item: piece,
                                showChevron: true,  // ✅ Chevron inside the cell!
                                onTap: {
                                    selectedPiece = piece
                                }
                            )
                        }
                        .listRowBackground(Color.clear)
                        .listRowSeparator(.hidden)
                        .listRowInsets(EdgeInsets(top: 8, leading: 16, bottom: 8, trailing: 16))
                    }
                    .onDelete(perform: requestDelete)
                }
                .listStyle(.plain)
                .scrollContentBackground(.hidden)
            }
        }
        .navigationTitle("My \(instrument.name) Pieces")
        .navigationBarTitleDisplayMode(.inline)
        .toolbar {
            ToolbarItem(placement: .navigationBarLeading) {
                Button {
                    dismiss()
                } label: {
                    HStack(spacing: 4) {
                        Image(systemName: "chevron.left")
                    }
                    .foregroundColor(.noctuneOnInfo)
                }
            }
            
            ToolbarItem(placement: .navigationBarTrailing) {
                NavigationLink(destination: PieceSearchView(instrument: instrument, namespace: namespace)) {
                    Image(systemName: "plus")
                        .foregroundColor(.noctuneOnInfo)
                }
            }
        }
        .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
        .alert(
            itemToDelete?.deleteConfirmationTitle ?? "Delete?",
            isPresented: $showingDeleteAlert
        ) {
            Button("Cancel", role: .cancel) {
                itemToDelete = nil
            }
            Button(itemToDelete?.deleteButtonText ?? "Delete", role: .destructive) {
                confirmDelete()
            }
        } message: {
            if let item = itemToDelete {
                Text(item.deleteConfirmationMessage)
            }
        }
        .onShake {
            print("🪇 Shaking: Time to delete all pieces in \(instrument.name)")
            if !instrumentPieces.isEmpty {
                showingShakeDeleteAlert = true
            }
        }
        .alert("Delete All Pieces?", isPresented: $showingShakeDeleteAlert) {
            Button("Cancel", role: .cancel) { }
            Button("Delete All", role: .destructive) {
                deleteAllPieces()
            }
        } message: {
            Text("This will permanently delete all \(instrumentPieces.count) \(instrument.name) piece\(instrumentPieces.count == 1 ? "" : "s") and their recordings. This action cannot be undone.")
        }
    }
    
    // MARK: - Private Methods
    
    /// Called when user swipes to delete
    private func requestDelete(at indexSet: IndexSet) {
        guard let index = indexSet.first else { return }
        let piece = instrumentPieces[index]
        
        itemToDelete = piece
        showingDeleteAlert = true
    }
    
    /// Confirms and performs the deletion
    private func confirmDelete() {
        guard let piece = itemToDelete as? MusicPiece else {
            itemToDelete = nil
            return
        }
        
        withAnimation {
            pieceDataManager.deletePiece(piece)
            print("Deleted piece: \(piece.title)")
        }
        
        itemToDelete = nil
    }
    
    private func deleteAllPieces() {
        let piecesToDelete = instrumentPieces
        
        withAnimation {
            for piece in piecesToDelete {
                pieceDataManager.deletePiece(piece)
            }
        }
        
        print("🗑️ Shake deleted all \(piecesToDelete.count) pieces from \(instrument.name)")
    }
}
