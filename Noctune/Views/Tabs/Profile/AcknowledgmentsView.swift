//
//  AcknowledgmentsView.swift
//  Noctune
//
//  Created by Georgia Kanellis on 7/11/2025.
//

import SwiftUI
import UIKit

struct AcknowledgmentsView: View {
    @Environment(\.dismiss) private var dismiss
    
    var body: some View {
        NavigationStack {
            ZStack {
                Color.noctunePrimaryBackground.ignoresSafeArea()
                
                AcknowledgmentsViewControllerWrapper()
            }
            .navigationTitle("Acknowledgments")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) {
                    Button {
                        dismiss()
                    } label: {
                        Image(systemName: "xmark")
                            .foregroundColor(.noctuneOnSurface)
                            .padding(8)
                    }
                }
            }
            .toolbarBackground(.ultraThinMaterial, for: .navigationBar)
        }
    }
}

// MARK: - UIKit Wrapper

struct AcknowledgmentsViewControllerWrapper: UIViewControllerRepresentable {
    
    func makeUIViewController(context: Context) -> AcknowledgmentsViewController {
        AcknowledgmentsViewController()
    }
    
    func updateUIViewController(_ uiViewController: AcknowledgmentsViewController, context: Context) {
        // No updates needed
    }
}

// MARK: - UIKit View Controller

class AcknowledgmentsViewController: UIViewController {
    
    private let scrollView = UIScrollView()
    private let contentView = UIView()
    private let stackView = UIStackView()
    
    // MARK: - Acknowledgment Data
    
    private let acknowledgments: [(title: String, description: String, license: String)] = [
        (
            title: "Foundation",
            description: "Apple's fundamental framework providing essential data types, collections, and operating system services including JSON encoding/decoding, file management, and date/time handling",
            license: "Copyright © Apple Inc. All rights reserved."
        ),
        (
            title: "AVFoundation",
            description: "Apple's framework for audio recording, playback, audio engine management, and real-time audio processing",
            license: "Copyright © Apple Inc. All rights reserved."
        ),
        (
            title: "SwiftUI",
            description: "Apple's declarative UI framework for building user interfaces across all Apple platforms",
            license: "Copyright © Apple Inc. All rights reserved."
        ),
        (
            title: "Charts",
            description: "Apple's Swift framework for data visualization and practice statistics display",
            license: "Copyright © Apple Inc. All rights reserved."
        ),
        (
            title: "Accelerate (vDSP)",
            description: "Apple's Accelerate framework providing vDSP for FFT-based pitch detection and digital signal processing in the chromatic tuner",
            license: "Copyright © Apple Inc. All rights reserved."
        ),
        (
            title: "IMSLP API",
            description: "International Music Score Library Project's MediaWiki API for classical music metadata, composer information, and piece details. Provides access to 680,000+ musical works.",
            license: "Open data, freely available under Creative Commons license. IMSLP/Petrucci Music Library."
        ),
        (
            title: "SF Symbols",
            description: "Apple's comprehensive icon library providing over 5,000 symbols used throughout the application",
            license: "Copyright © Apple Inc. Subject to Xcode and Apple SDKs Agreement."
        ),
        (
            title: "UserDefaults & FileManager",
            description: "Apple's frameworks for data persistence and audio file management",
            license: "Copyright © Apple Inc. All rights reserved."
        ),
        (
            title: "Claude AI (Anthropic)",
            description: "AI assistant used for development guidance, code architecture decisions, and implementation support throughout the project development lifecycle",
            license: "Development assistance provided by Anthropic PBC."
        )
    ]
    
    // MARK: - Lifecycle
    
    override func viewDidLoad() {
        super.viewDidLoad()
        
        setupViews()
        buildContent()
    }
    
    // MARK: - Setup
    
    private func setupViews() {
        view.backgroundColor = .clear  // ← Transparent to show SwiftUI background
        
        // Configure scroll view
        scrollView.translatesAutoresizingMaskIntoConstraints = false
        view.addSubview(scrollView)
        
        // Configure content view
        contentView.translatesAutoresizingMaskIntoConstraints = false
        scrollView.addSubview(contentView)
        
        // Configure stack view
        stackView.translatesAutoresizingMaskIntoConstraints = false
        stackView.axis = .vertical
        stackView.spacing = 20  
        stackView.alignment = .fill
        contentView.addSubview(stackView)
        
        // Layout constraints
        NSLayoutConstraint.activate([
            // Scroll view
            scrollView.topAnchor.constraint(equalTo: view.topAnchor),
            scrollView.leadingAnchor.constraint(equalTo: view.leadingAnchor),
            scrollView.trailingAnchor.constraint(equalTo: view.trailingAnchor),
            scrollView.bottomAnchor.constraint(equalTo: view.bottomAnchor),
            
            // Content view
            contentView.topAnchor.constraint(equalTo: scrollView.topAnchor),
            contentView.leadingAnchor.constraint(equalTo: scrollView.leadingAnchor),
            contentView.trailingAnchor.constraint(equalTo: scrollView.trailingAnchor),
            contentView.bottomAnchor.constraint(equalTo: scrollView.bottomAnchor),
            contentView.widthAnchor.constraint(equalTo: scrollView.widthAnchor),
            
            // Stack view
            stackView.topAnchor.constraint(equalTo: contentView.topAnchor, constant: 20),
            stackView.leadingAnchor.constraint(equalTo: contentView.leadingAnchor, constant: 20),
            stackView.trailingAnchor.constraint(equalTo: contentView.trailingAnchor, constant: -20),
            stackView.bottomAnchor.constraint(equalTo: contentView.bottomAnchor, constant: -20)
        ])
    }
    
    private func buildContent() {
        // Header
        let headerLabel = UILabel()
        headerLabel.text = "Built with 💛 using the following technologies:"
        headerLabel.font = .preferredFont(forTextStyle: .subheadline)
        headerLabel.textColor = UIColor(Color.noctuneTitle)
        headerLabel.numberOfLines = 0
        stackView.addArrangedSubview(headerLabel)
        
        // Add each acknowledgment
        for acknowledgment in acknowledgments {
            let card = createAcknowledgmentCard(
                title: acknowledgment.title,
                description: acknowledgment.description,
                license: acknowledgment.license
            )
            stackView.addArrangedSubview(card)
        }
    }
    
    private func createAcknowledgmentCard(title: String, description: String, license: String) -> UIView {
        let container = UIView()
        container.backgroundColor = UIColor(Color.noctuneSurface)
        container.layer.cornerRadius = 16
        
        // Add subtle shadow like other cards
        container.layer.shadowColor = UIColor(Color.noctuneOnLanding.opacity(0.1)).cgColor
        container.layer.shadowOffset = CGSize(width: 0, height: 4)
        container.layer.shadowRadius = 8
        container.layer.shadowOpacity = 1.0
        
        let cardStack = UIStackView()
        cardStack.translatesAutoresizingMaskIntoConstraints = false
        cardStack.axis = .vertical
        cardStack.spacing = 8
        container.addSubview(cardStack)
        
        // Title
        let titleLabel = UILabel()
        titleLabel.text = title
        titleLabel.font = .preferredFont(forTextStyle: .headline)
        titleLabel.textColor = UIColor(Color.noctuneOnLanding)
        cardStack.addArrangedSubview(titleLabel)
        
        // Description
        let descLabel = UILabel()
        descLabel.text = description
        descLabel.font = .preferredFont(forTextStyle: .subheadline)
        descLabel.textColor = .secondaryLabel
        descLabel.numberOfLines = 0
        cardStack.addArrangedSubview(descLabel)
        
        // License
        let licenseLabel = UILabel()
        licenseLabel.text = license
        licenseLabel.font = .preferredFont(forTextStyle: .caption1)
        licenseLabel.textColor = .tertiaryLabel
        licenseLabel.numberOfLines = 0
        cardStack.addArrangedSubview(licenseLabel)
        
        // Layout
        NSLayoutConstraint.activate([
            cardStack.topAnchor.constraint(equalTo: container.topAnchor, constant: 16),
            cardStack.leadingAnchor.constraint(equalTo: container.leadingAnchor, constant: 16),
            cardStack.trailingAnchor.constraint(equalTo: container.trailingAnchor, constant: -16),
            cardStack.bottomAnchor.constraint(equalTo: container.bottomAnchor, constant: -16)
        ])
        
        return container
    }
}

// MARK: - Preview

#Preview {
    AcknowledgmentsView()
}
