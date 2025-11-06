//
//  InformationRow.swift
//  Noctune
//
//  Created by Georgia Kanellis on 17/9/2025.
//

import SwiftUI

struct InformationRow: View {
    let label: String
    let value: String
    let labelWidth: CGFloat
    
    init(label: String, value: String, labelWidth: CGFloat = 120) {
        self.label = label
        self.value = value
        self.labelWidth = labelWidth
    }
    
    var body: some View {
        HStack(alignment: .top, spacing: 8) {
            Text("\(label):")
                .fontWeight(.medium)
                .foregroundColor(.noctuneOnSurface)
                .frame(width: labelWidth, alignment: .leading)
            
            Text(value)
                .foregroundColor(.noctuneOnSurface.opacity(0.8))
                .fixedSize(horizontal: false, vertical: true)
            
            Spacer()
        }
        .padding(.vertical, 2)
    }
}
