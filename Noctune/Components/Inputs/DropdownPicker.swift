//
//  DropdownPicker.swift
//  Noctune
//
//  Created by Georgia Kanellis on 1/11/2025.
//

import SwiftUI

struct DropdownPicker<Item: Identifiable>: View {
    let items: [Item]
    @Binding var selection: Item?
    let placeholder: String
    let titleKeyPath: KeyPath<Item, String>
    let subtitleKeyPath: KeyPath<Item, String>?
    
    /// Initializer with subtitle
    init(
        items: [Item],
        selection: Binding<Item?>,
        placeholder: String,
        titleKeyPath: KeyPath<Item, String>,
        subtitleKeyPath: KeyPath<Item, String>
    ) {
        self.items = items
        self._selection = selection
        self.placeholder = placeholder
        self.titleKeyPath = titleKeyPath
        self.subtitleKeyPath = subtitleKeyPath
    }
    
    /// Initializer without subtitle (title only)
    init(
        items: [Item],
        selection: Binding<Item?>,
        placeholder: String,
        titleKeyPath: KeyPath<Item, String>
    ) {
        self.items = items
        self._selection = selection
        self.placeholder = placeholder
        self.titleKeyPath = titleKeyPath
        self.subtitleKeyPath = nil
    }
    
    var body: some View {
        Menu {
            ForEach(items) { item in
                Button(action: {
                    selection = item
                }) {
                    VStack(alignment: .leading) {
                        Text(item[keyPath: titleKeyPath])
                        if let subtitleKeyPath = subtitleKeyPath {
                            Text(item[keyPath: subtitleKeyPath])
                                .font(.caption)
                        }
                    }
                }
            }
        } label: {
            HStack {
                VStack(alignment: .leading, spacing: 4) {
                    if let selectedItem = selection {
                        Text(selectedItem[keyPath: titleKeyPath])
                            .font(.body)
                            .foregroundColor(.noctuneOnSurface)
                        
                        if let subtitleKeyPath = subtitleKeyPath {
                            Text(selectedItem[keyPath: subtitleKeyPath])
                                .font(.caption)
                                .foregroundColor(.noctuneOnSurface.opacity(0.7))
                        }
                    } else {
                        Text(placeholder)
                            .foregroundColor(.noctuneOnSurface.opacity(0.5))
                    }
                }
                
                Spacer()
                
                Image(systemName: "chevron.up.chevron.down")
                    .font(.caption)
                    .foregroundColor(.noctuneOnSurface.opacity(0.5))
            }
            .padding()
            .background(
                RoundedRectangle(cornerRadius: 24)
                    .fill(.ultraThinMaterial)
                    .overlay(
                        RoundedRectangle(cornerRadius: 24)
                            .fill(Color.noctuneSurface.opacity(0.9))
                    )
            )
        }
    }
}

// MARK: - Preview

struct DropdownPicker_Previews: PreviewProvider {
    struct TestItem: Identifiable {
        let id = UUID()
        let name: String
        let description: String
    }
    
    struct PreviewWrapper: View {
        @State private var selectedItem: TestItem?
        
        let items = [
            TestItem(name: "First Item", description: "First description"),
            TestItem(name: "Second Item", description: "Second description"),
            TestItem(name: "Third Item", description: "Third description")
        ]
        
        var body: some View {
            VStack(spacing: 20) {
                Text("With Subtitle")
                    .font(.headline)
                    .foregroundColor(.noctuneOnSurface)
                
                DropdownPicker(
                    items: items,
                    selection: $selectedItem,
                    placeholder: "Select an item...",
                    titleKeyPath: \.name,
                    subtitleKeyPath: \.description
                )
                .padding()
                
                Text("Title Only")
                    .font(.headline)
                    .foregroundColor(.noctuneOnSurface)
                
                DropdownPicker(
                    items: items,
                    selection: $selectedItem,
                    placeholder: "Select an item...",
                    titleKeyPath: \.name
                )
                .padding()
                
                if let selected = selectedItem {
                    Text("Selected: \(selected.name)")
                        .foregroundColor(.noctuneOnSurface)
                }
            }
            .frame(maxWidth: .infinity, maxHeight: .infinity)
            .background(Color.noctunePrimaryBackground)
        }
    }
    
    static var previews: some View {
        PreviewWrapper()
    }
}
