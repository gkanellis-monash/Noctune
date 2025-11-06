//
//  SegmentDisplayable.swift
//  Noctune
//
//  Created by Georgia Kanellis on 6/11/2025.
//

import SwiftUI

protocol SegmentDisplayable: Hashable, RawRepresentable where RawValue == String {
    /// The content to display in the segment (can be text, icon, or custom view)
    @ViewBuilder
    var displayContent: AnyView { get }
}
