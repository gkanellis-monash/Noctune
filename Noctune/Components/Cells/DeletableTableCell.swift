//
//  DeletableTableCell.swift
//  Noctune
//
//  Created by Georgia Kanellis on 2/11/2025.
//  A wrapper that adds swipe-to-delete functionality to any DeletableItem
//

import SwiftUI

struct DeletableTableCell<Item: DeletableItem>: View {
    // MARK: - Properties
    
    let item: Item
    let onDelete: (Item) -> Void
    let onTap: (() -> Void)?
    let showChevron: Bool
    
    @State private var showingDeleteAlert = false
    
    // MARK: - Initialiser
    
    init(
        item: Item,
        showChevron: Bool = true,
        onTap: (() -> Void)? = nil,
        onDelete: @escaping (Item) -> Void
    ) {
        self.item = item
        self.showChevron = showChevron
        self.onTap = onTap
        self.onDelete = onDelete
    }
    
    // MARK: - Body
    
    var body: some View {
        GenericTableCell(item: item, showChevron: showChevron, onTap: onTap)
            .swipeActions(edge: .trailing, allowsFullSwipe: false) {
                Button(role: .destructive) {
                    showingDeleteAlert = true
                } label: {
                    Label("Delete", systemImage: "trash")
                }
            }
            .alert(item.deleteConfirmationTitle, isPresented: $showingDeleteAlert) {
                Button("Cancel", role: .cancel) {
                    // Do nothing, just dismiss
                }
                Button(item.deleteButtonText, role: .destructive) {
                    // Delay deletion slightly to let alert dismiss properly
                    DispatchQueue.main.asyncAfter(deadline: .now() + 0.1) {
                        onDelete(item)
                    }
                }
            } message: {
                Text(item.deleteConfirmationMessage)
            }
    }
}
