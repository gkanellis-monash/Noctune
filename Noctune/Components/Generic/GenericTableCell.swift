//
//  GenericTableCell.swift
//  Noctune
//
//  Created by Georgia Kanellis on 2/11/2025.
//  A reusable table cell that works with any ListDisplayable item

import SwiftUI

struct GenericTableCell<Item: ListDisplayable>: View {
    // MARK: - Properties
    
    let item: Item
    let showChevron: Bool
    let onTap: (() -> Void)?
    
    // MARK: - Initializer
    
    /// Creates a generic table cell
    /// - Parameters:
    ///   - item: The item to display (must conform to ListDisplayable)
    ///   - showChevron: Whether to show the right-facing chevron (default: true)
    ///   - onTap: Optional action when the cell is tapped
    init(
        item: Item,
        showChevron: Bool = true,
        onTap: (() -> Void)? = nil
    ) {
        self.item = item
        self.showChevron = showChevron
        self.onTap = onTap
    }
    
    // MARK: - Body
    
    var body: some View {
        // Only wrap in Button if there's a tap action
        if let tapAction = onTap {
            Button(action: tapAction) {
                cellContent
            }
            .buttonStyle(.plain)
        } else {
            cellContent
        }
    }
    
    // MARK: - Cell Content
    
    /// The actual cell content (shared between tappable and non-tappable versions)
    private var cellContent: some View {
        HStack(spacing: 12) {
            // Left: Icon
            Image(systemName: item.displayIcon)
                .font(.title3)
                .foregroundColor(.noctuneOnLanding)
                .frame(width: 40, height: 40)
                .background(Color.noctuneOnLanding.opacity(0.1))
                .cornerRadius(10)
            
            // Middle: Text content
            VStack(alignment: .leading, spacing: 4) {
                // Title
                Text(item.displayTitle)
                    .font(.body)
                    .fontWeight(.medium)
                    .foregroundColor(.noctuneOnSurface)
                    .lineLimit(2)
                    .multilineTextAlignment(.leading)
                
                // Subtitle (if it exists)
                if let subtitle = item.displaySubtitle {
                    Text(subtitle)
                        .font(.subheadline)
                        .foregroundColor(.noctuneOnSurface.opacity(0.7))
                        .lineLimit(1)
                }
            }
            
            Spacer()
            
            // Right: Chevron (optional)
            if showChevron {
                Image(systemName: "chevron.right")
                    .foregroundColor(.noctuneOnSurface.opacity(0.4))
                    .font(.caption)
            }
        }
        .padding()
        .background(
            ZStack {
               RoundedRectangle(cornerRadius: 24, style: .continuous)
                   .fill(.ultraThinMaterial) // native SwiftUI blur
               RoundedRectangle(cornerRadius: 24, style: .continuous)
                   .fill(Color.noctuneSurface.opacity(0.9)) // your color tint
           }
        )
        .contentShape(Rectangle())
    }
}
