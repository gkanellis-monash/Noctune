//
//  OpenOpusService.swift
//  Noctune
//
//  Created by Georgia Kanellis on [Today's Date]
//

import Foundation

/// Service class for interacting with the OpenOpus API
/// OpenOpus provides free, open metadata for classical music
/// API Documentation: https://openopus.org/
class OpenOpusService {
    
    // MARK: - Singleton
    /// Shared instance - ensures one service handles all API calls
    static let shared = OpenOpusService()
    
    // MARK: - Properties
    private let baseURL = "https://api.openopus.org"
    
    /// Private initializer enforces singleton pattern
    private init() {}
    
    // MARK: - Response Models
    
    /// Response wrapper for composer search
    private struct ComposerSearchResponse: Codable {
        let composers: [Composer]
    }
    
    /// Represents a composer from the API
    struct Composer: Codable, Identifiable {
        let id: String
        let name: String
        let completeName: String
        let birth: String?
        let death: String?
        let epoch: String?
        let portrait: String?
        
        enum CodingKeys: String, CodingKey {
            case id, name, birth, death, epoch, portrait
            case completeName = "complete_name"
        }
    }
    
    private func APIPieceWithComposer(
        id: String,
        title: String,
        subtitle: String?,
        genre: String?,
        popular: String?,
        recommended: String?,
        composer: String
    ) -> APIPiece {
        return APIPiece(
            id: id,
            title: title,
            subtitle: subtitle,
            genre: genre,
            popular: popular,
            recommended: recommended,
            composerName: composer
        )
    }
    
    /// Response wrapper for works search
    private struct WorksResponse: Codable {
        let works: [Work]
    }
    
    /// Internal work model (matches API exactly)
    private struct Work: Codable {
        let id: String
        let title: String
        let subtitle: String?
        let genre: String?
        let popular: String?
        let recommended: String?
    }
    
    // MARK: - Public API Methods
    
    /// Search for composers by name
    /// - Parameter name: The composer name to search for (e.g., "Beethoven")
    /// - Returns: Array of matching composers
    /// - Throws: NetworkError if request fails
    func searchComposer(name: String) async throws -> [Composer] {
        // Build URL: /composer/list/search/{name}.json
        let endpoint = "/composer/list/search/\(name).json"
        guard let url = buildURL(endpoint: endpoint) else {
            throw NetworkError.invalidURL
        }
        
        // Make request and decode response
        let response: ComposerSearchResponse = try await fetchData(from: url)
        return response.composers
    }
    
    /// Get all works by a specific composer
    /// - Parameters:
    ///   - composerId: The OpenOpus composer ID (e.g., "196" for Beethoven)
    ///   - composerName: The composer's full name (for display purposes)
    /// - Returns: Array of APIPiece objects with composer name populated
    /// - Throws: NetworkError if request fails
    func getWorks(composerId: String, composerName: String) async throws -> [APIPiece] {
        // Build URL: /work/list/composer/{composerId}/genre/all.json
        let endpoint = "/work/list/composer/\(composerId)/genre/all.json"
        guard let url = buildURL(endpoint: endpoint) else {
            throw NetworkError.invalidURL
        }
        
        // Make request and decode response
        let response: WorksResponse = try await fetchData(from: url)
        
        // Convert internal Work model to APIPiece (which includes composer name)
        return response.works.map { work in
            APIPieceWithComposer(
                id: work.id,
                title: work.title,
                subtitle: work.subtitle,
                genre: work.genre,
                popular: work.popular,
                recommended: work.recommended,
                composer: composerName
            )
        }
    }
    
    /// Search for specific works by a composer
    /// - Parameters:
    ///   - composerId: The OpenOpus composer ID
    ///   - composerName: The composer's full name
    ///   - query: Search term (e.g., "sonata")
    /// - Returns: Array of matching APIPiece objects
    /// - Throws: NetworkError if request fails
    func searchWorks(composerId: String, composerName: String, query: String) async throws -> [APIPiece] {
        // URL encode the query to handle spaces and special characters
        guard let encodedQuery = query.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) else {
            throw NetworkError.invalidURL
        }
        
        // Build URL: /work/list/composer/{composerId}/genre/all/search/{query}.json
        let endpoint = "/work/list/composer/\(composerId)/genre/all/search/\(encodedQuery).json"
        guard let url = buildURL(endpoint: endpoint) else {
            throw NetworkError.invalidURL
        }
        
        // Debug logging
        print("Searching \(composerName) (ID: \(composerId)) for: \(query)")
        print("URL: \(url.absoluteString)")
        
        do {
            // Make request and decode response
            let response: WorksResponse = try await fetchData(from: url)
            
            print("✅ Found \(response.works.count) works for \(composerName)")
            
            // Convert internal Work model to APIPiece (with composer name)
            return response.works.map { work in
                APIPieceWithComposer(
                    id: work.id,
                    title: work.title,
                    subtitle: work.subtitle,
                    genre: work.genre,
                    popular: work.popular,
                    recommended: work.recommended,
                    composer: composerName
                )
            }
        } catch {
            print("❌ Error searching \(composerName): \(error)")
            throw error
        }
    }
    
    // MARK: - Private Helper Methods
    
    /// Builds a complete URL from an endpoint path
    /// - Parameter endpoint: The API endpoint (e.g., "/composer/list/search/beethoven.json")
    /// - Returns: Complete URL, or nil if invalid
    private func buildURL(endpoint: String) -> URL? {
        let urlString = baseURL + endpoint
        return URL(string: urlString)
    }
    
    /// Generic method to fetch and decode JSON data
    /// - Parameter url: The URL to fetch from
    /// - Returns: Decoded object of type T
    /// - Throws: NetworkError for various failure cases
    private func fetchData<T: Decodable>(from url: URL) async throws -> T {
        do {
            // Make the network request
            let (data, response) = try await URLSession.shared.data(from: url)
            
            // Check for valid HTTP response
            guard let httpResponse = response as? HTTPURLResponse else {
                throw NetworkError.invalidResponse
            }
            
            // Check status code
            guard (200...299).contains(httpResponse.statusCode) else {
                throw NetworkError.httpError(statusCode: httpResponse.statusCode)
            }
            
            // Decode JSON to the expected type
            let decoder = JSONDecoder()
            let decodedData = try decoder.decode(T.self, from: data)
            return decodedData
            
        } catch let error as NetworkError {
            // Re-throw our custom errors
            throw error
        } catch let decodingError as DecodingError {
            // Handle JSON decoding errors
            print("Decoding error: \(decodingError)")
            throw NetworkError.decodingError
        } catch {
            // Handle any other errors (network issues, etc.)
            print("Network error: \(error)")
            throw NetworkError.networkError(error)
        }
    }
    
    // MARK: - Global Piece Search

    /// Popular composers to search across for global piece search
    private let popularComposerIds = [
        ("196", "Ludwig van Beethoven"),     // Classical/Romantic
        ("179", "Wolfgang Amadeus Mozart"),  // Classical
        ("25", "Frédéric Chopin"),           // Romantic
        ("29", "Johann Sebastian Bach"),     // Baroque
        ("50", "Claude Debussy"),            // Impressionist
        ("153", "Pyotr Ilyich Tchaikovsky"), // Romantic
        ("30", "Johannes Brahms"),           // Romantic
        ("141", "Antonio Vivaldi"),          // Baroque
        ("83", "George Frideric Handel"),    // Baroque
        ("127", "Franz Schubert")            // Romantic
    ]

    /// Search for pieces across multiple popular composers
    /// This provides a "global search" experience by querying multiple composers concurrently
    /// - Parameter query: Search term (e.g., "sonata", "moonlight")
    /// - Returns: Array of APIPieces with composer names populated
    /// - Throws: NetworkError if all requests fail
    func searchPiecesGlobally(query: String) async throws -> [APIPiece] {
        // Prevent empty searches
        guard !query.isEmpty else {
            return []
        }
        
        // Search all composers concurrently using async let
        async let beethoven = searchWorksForComposer("196", "Ludwig van Beethoven", query: query)
        async let mozart = searchWorksForComposer("179", "Wolfgang Amadeus Mozart", query: query)
        async let chopin = searchWorksForComposer("25", "Frédéric Chopin", query: query)
        async let bach = searchWorksForComposer("29", "Johann Sebastian Bach", query: query)
        async let debussy = searchWorksForComposer("50", "Claude Debussy", query: query)
        async let tchaikovsky = searchWorksForComposer("153", "Pyotr Ilyich Tchaikovsky", query: query)
        async let brahms = searchWorksForComposer("30", "Johannes Brahms", query: query)
        async let vivaldi = searchWorksForComposer("141", "Antonio Vivaldi", query: query)
        async let handel = searchWorksForComposer("83", "George Frideric Handel", query: query)
        async let schubert = searchWorksForComposer("127", "Franz Schubert", query: query)
        
        // Wait for all results
        let allResults: [Result<[APIPiece], Error>] = await [
            beethoven,
            mozart,
            chopin,
            bach,
            debussy,
            tchaikovsky,
            brahms,
            vivaldi,
            handel,
            schubert
        ]

        // Combine all successful results
        let combinedPieces = allResults.compactMap { result -> [APIPiece]? in
            try? result.get()  // Extract value from Result
        }.flatMap { $0 }

        // Sort by popularity (popular pieces first)
        let sortedPieces = combinedPieces.sorted { piece1, piece2 in
            let popular1 = piece1.popular == "1"
            let popular2 = piece2.popular == "1"
            
            if popular1 && !popular2 {
                return true
            } else if !popular1 && popular2 {
                return false
            } else {
                return piece1.title < piece2.title
            }
        }

        return sortedPieces
    }

    /// Helper method to search works for a single composer
    /// Returns empty array on error instead of throwing (so global search continues)
    private func searchWorksForComposer(
        _ composerId: String,
        _ composerName: String,
        query: String
    ) async -> Result<[APIPiece], Error> {
        do {
            let works = try await searchWorks(
                composerId: composerId,
                composerName: composerName,
                query: query
            )
            return .success(works)
        } catch {
            // Log error but don't fail the entire search
            print("Failed to search \(composerName): \(error)")
            return .failure(error)
        }
    }
}

// MARK: - Error Types

/// Custom error types for network operations
enum NetworkError: LocalizedError {
    case invalidURL
    case invalidResponse
    case httpError(statusCode: Int)
    case decodingError
    case networkError(Error)
    
    /// User-friendly error descriptions
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL configuration"
        case .invalidResponse:
            return "Invalid response from server"
        case .httpError(let statusCode):
            return "Server error: \(statusCode)"
        case .decodingError:
            return "Failed to parse server response"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        }
    }
}
