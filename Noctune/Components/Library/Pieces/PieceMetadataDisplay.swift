//
//  PieceMetadataDisplay.swift
//  Noctune
//
//  Created by Georgia Kanellis on 7/11/2025.
//

import SwiftUI

struct PieceMetadataDisplay: View {
    // All metadata fields as optional parameters
    let composerName: String
    let composerLifespan: String?
    let composerNationality: String?
    let composerPeriod: String?
    let epochDescription: String?
    let pieceStyle: String?
    let compositionYear: String?
    let firstPerformance: String?
    let firstPublication: String?
    let opusNumber: String?
    let key: String?
    let instrumentation: String?
    let subtitle: String?
    let genre: String?
    let isPopular: Bool?
    let isRecommended: Bool?
    let extraInformation: String?
    
    var body: some View {
        VStack(alignment: .leading, spacing: 16) {
            // MARK: - Metadata Grid (2 columns)
            LazyVGrid(columns: [
                GridItem(.flexible(), spacing: 12),
                GridItem(.flexible(), spacing: 12)
            ], spacing: 12) {
                
                // Composer Info
                if let lifespan = composerLifespan {
                    MetadataCard(
                        icon: "person.fill",
                        label: "Composer",
                        value: "\(composerName) (\(lifespan))"
                    )
                } else {
                    MetadataCard(
                        icon: "person.fill",
                        label: "Composer",
                        value: composerName
                    )
                }
                
                // Nationality
                if let nationality = composerNationality {
                    MetadataCard(
                        icon: "flag",
                        label: "Nationality",
                        value: nationality
                    )
                }
                
                // Period
                if let period = composerPeriod {
                    MetadataCard(
                        icon: "clock.fill",
                        label: "Period",
                        value: period
                    )
                }
                
                // Piece Style
                if let style = pieceStyle {
                    MetadataCard(
                        icon: "paintbrush.fill",
                        label: "Style",
                        value: style
                    )
                }
                
                // Composition Year
                if let year = compositionYear {
                    MetadataCard(
                        icon: "calendar.badge.clock",
                        label: "Composed",
                        value: year
                    )
                }
                
                // First Publication
                if let publication = firstPublication {
                    MetadataCard(
                        icon: "book.closed",
                        label: "Published",
                        value: publication
                    )
                }
                
                // Opus Number
                if let opus = opusNumber {
                    MetadataCard(
                        icon: "number",
                        label: "Opus",
                        value: opus
                    )
                }
                
                // Key
                if let key = key {
                    MetadataCard(
                        icon: "music.note",
                        label: "Key",
                        value: key
                    )
                }
                
                // Instrumentation
                if let instrumentation = instrumentation {
                    MetadataCard(
                        icon: "guitars",
                        label: "Written for",
                        value: instrumentation
                    )
                }
                
                // Subtitle
                if let subtitle = subtitle {
                    MetadataCard(
                        icon: "music.note",
                        label: "Subtitle",
                        value: subtitle
                    )
                }
                
                // Genre
                if let genre = genre {
                    MetadataCard(
                        icon: "music.note.list",
                        label: "Genre",
                        value: genre
                    )
                }
                
                // Popular badge
                if isPopular == true {
                    MetadataCard(
                        icon: "star.fill",
                        label: "Status",
                        value: "Popular"
                    )
                }
                
                // Recommended badge
                if isRecommended == true {
                    MetadataCard(
                        icon: "hand.thumbsup.fill",
                        label: "Status",
                        value: "Recommended"
                    )
                }
            }
            
            // MARK: - First Performance (Full Width Card)
            if let performance = firstPerformance {
                VStack(alignment: .leading, spacing: 8) {
                    HStack {
                        Image(systemName: "theatermasks")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.noctuneOnLanding)
                        Text("First Performance")
                            .font(.caption)
                            .fontWeight(.bold)
                            .foregroundColor(.noctuneOnLanding)
                    }
                    Text(performance)
                        .font(.subheadline)
                        .foregroundColor(.noctuneOnPrimary)
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    ZStack {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(.ultraThinMaterial)
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Color.noctuneSurface.opacity(0.9))
                    }
                )
            }
            
            // MARK: - Extra Information Section (Full Width)
            if let extraInfo = extraInformation, !extraInfo.isEmpty {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Background")
                        .font(.headline)
                        .foregroundColor(.noctuneOnAccent)
                    
                    Text(extraInfo)
                        .font(.subheadline)
                        .foregroundColor(.noctuneOnAccent.opacity(0.8))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    ZStack {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(.ultraThinMaterial)
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Color.noctuneAccent.opacity(0.6))
                    }
                )
            }
            
            // MARK: - Performance Practice (Full Width)
            if let periodDesc = epochDescription {
                VStack(alignment: .leading, spacing: 12) {
                    Text("Performance Practice")
                        .font(.headline)
                        .foregroundColor(.noctuneOnAccent)
                    
                    Text(periodDesc)
                        .font(.subheadline)
                        .foregroundColor(.noctuneOnAccent.opacity(0.8))
                        .fixedSize(horizontal: false, vertical: true)
                }
                .padding()
                .frame(maxWidth: .infinity, alignment: .leading)
                .background(
                    ZStack {
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(.ultraThinMaterial)
                        RoundedRectangle(cornerRadius: 16, style: .continuous)
                            .fill(Color.noctuneAccent.opacity(0.6))
                    }
                )
            }
        }
    }
}

// MARK: - Convenience Initialisers

extension PieceMetadataDisplay {
    /// Initialise from APIPiece (for AddSpecificPieceView)
    init(apiPiece: APIPiece) {
        self.composerName = apiPiece.composerName
        self.composerLifespan = apiPiece.composerLifespan
        self.composerNationality = apiPiece.composerNationality
        self.composerPeriod = apiPiece.composerPeriod
        self.epochDescription = apiPiece.periodDescription
        self.pieceStyle = apiPiece.pieceStyle
        self.compositionYear = apiPiece.compositionYear
        self.firstPerformance = apiPiece.firstPerformance
        self.firstPublication = apiPiece.firstPublication
        self.opusNumber = apiPiece.opusNumber
        self.key = apiPiece.key
        self.instrumentation = apiPiece.instrumentationText
        self.subtitle = apiPiece.subtitle
        self.genre = apiPiece.genre
        self.isPopular = apiPiece.popular == "1"
        self.isRecommended = apiPiece.recommended == "1"
        self.extraInformation = apiPiece.extraInformation
    }
    
    /// Initialise from MusicPiece (for PieceDetailView)
    init(piece: MusicPiece) {
        self.composerName = piece.composer
        self.composerLifespan = piece.composerLifespan
        self.composerNationality = piece.composerNationality
        self.composerPeriod = piece.composerEpoch
        self.epochDescription = piece.periodDescription
        self.pieceStyle = piece.pieceStyle
        self.compositionYear = piece.compositionYear
        self.firstPerformance = piece.firstPerformance
        self.firstPublication = piece.firstPublication
        self.opusNumber = piece.opusNumber
        self.key = piece.key
        self.instrumentation = piece.instrumentation
        self.subtitle = piece.subtitle
        self.genre = piece.genre
        self.isPopular = piece.isPopular
        self.isRecommended = piece.isRecommended
        self.extraInformation = piece.extraInformation
    }
}
