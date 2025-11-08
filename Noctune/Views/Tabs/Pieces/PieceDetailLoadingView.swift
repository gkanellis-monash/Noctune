//
//  PieceDetailLoadingView.swift
//  Noctune
//
//  Created by Georgia Kanellis on 8/11/2025.
//


import SwiftUI

struct PieceDetailLoadingView: View {
    let searchResult: SearchResult
    let instrument: Instrument
    var namespace: Namespace.ID

    @StateObject private var controller: PieceDetailController

    let addPieceController: AddPieceController

    var onSave: (() -> Void)?

    // Create the StateObject once in init
    init(
        searchResult: SearchResult,
        instrument: Instrument,
        namespace: Namespace.ID,
        addPieceController: AddPieceController,
        onSave: (() -> Void)? = nil,
        service: IMSLPServiceProtocol = IMSLPServiceAdapter()
    ) {
        self.searchResult = searchResult
        self.instrument = instrument
        self.namespace = namespace
        self.addPieceController = addPieceController
        self.onSave = onSave
        _controller = StateObject(wrappedValue: PieceDetailController(service: service))
    }

    var body: some View {
        ZStack {
            WaveBackgroundStatic()

            if controller.isLoading {
                VStack(spacing: 16) {
                    ProgressView()
                    Text("Loading piece details...")
                        .foregroundColor(.noctuneOnSurface.opacity(0.7))
                }
            } else if let error = controller.errorMessage {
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
            } else if let piece = controller.piece {
                AddSpecificPieceView(
                    piece: piece,
                    instrument: instrument,
                    namespace: namespace,
                    controller: addPieceController,
                    onSave: onSave
                )
            }
        }
        .navigationBarTitleDisplayMode(.inline)
        .task(id: searchResult.pageTitle) {
            controller.load(pageTitle: searchResult.pageTitle)
        }
        .onDisappear {
            controller.cancel()
        }
    }
}
