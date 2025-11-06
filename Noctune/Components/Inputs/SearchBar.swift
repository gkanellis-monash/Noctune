//
//  SearchBar.swift
//  Noctune
//
//  Created by Georgia Kanellis on 19/9/2025.
//

import SwiftUI

struct SearchBar: View {
    @Binding var searchText: String
    
    var body: some View {
        HStack {
            Image(systemName: "magnifyingglass")
                .foregroundColor(.noctuneOnSurface.opacity(0.6))
                .padding(.leading, 8)
            
            TextField("Search", text: $searchText)
                .foregroundColor(.noctuneOnSurface)
        }
        .padding()
        .background(Color.noctuneSurface.opacity(0.3))
        .cornerRadius(25)
    }
}
