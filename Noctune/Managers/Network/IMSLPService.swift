//
//  IMSLPService.swift
//  Noctune
//
//  Created by Georgia Kanellis on 8/11/2025.
//  IMSLP (International Music Score Library Project) API Service
//  Documentation: https://imslp.org/wiki/IMSLP:API
//

import Foundation

// ADD to IMSLPError enum (around line 450):
enum IMSLPError: LocalizedError {
    case invalidURL
    case invalidResponse
    case decodingError
    case noResults
    case composerNotFound
    case networkError(Error)  // ADD THIS
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid IMSLP URL"
        case .invalidResponse:
            return "Invalid response from IMSLP"
        case .decodingError:
            return "Failed to parse IMSLP data"
        case .noResults:
            return "No results found"
        case .composerNotFound:
            return "Composer information not available"
        case .networkError(let error):  // ADD THIS
            return "Network error: \(error.localizedDescription)"
        }
    }
}

// ADD AFTER ParseResponse:
struct ErrorResponse: Codable {
    let error: APIError
}

struct APIError: Codable {
    let code: String
    let info: String
}

class IMSLPService {
    
    // MARK: - Singleton
    static let shared = IMSLPService()
    
    // MARK: - Properties
    private let baseURL = "https://imslp.org/api.php"
    private var composerCache: [String: ComposerInfo] = [:]
    
    private init() {}
    
    // MARK: - Public API
    
    /// Search for pieces across IMSLP
    /// Returns page titles that can be parsed for full metadata
    func searchPieces(query: String, limit: Int = 20) async throws -> [SearchResult] {
        guard !query.isEmpty else { return [] }
        
        var components = URLComponents(string: baseURL)!
        components.queryItems = [
            URLQueryItem(name: "action", value: "opensearch"),
            URLQueryItem(name: "search", value: query),
            URLQueryItem(name: "limit", value: String(limit)),
            URLQueryItem(name: "namespace", value: "0"), // Main namespace (works/pieces)
            URLQueryItem(name: "format", value: "json")
        ]
        
        guard let url = components.url else {
            throw IMSLPError.invalidURL
        }
        
        print("🔍 Searching IMSLP: \(query)")
        print("📡 URL: \(url.absoluteString)")
        
        do {
            // Set a longer timeout
            var request = URLRequest(url: url)
            request.timeoutInterval = 30.0
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            print("📦 Received \(data.count) bytes")
            
            guard let httpResponse = response as? HTTPURLResponse else {
                print("❌ Invalid response type")
                throw IMSLPError.invalidResponse
            }
            
            print("📊 HTTP Status: \(httpResponse.statusCode)")
            
            guard (200...299).contains(httpResponse.statusCode) else {
                print("❌ Bad HTTP status: \(httpResponse.statusCode)")
                throw IMSLPError.invalidResponse
            }
            
            // Debug: Print raw response
            if let jsonString = String(data: data, encoding: .utf8) {
                print("📄 Raw JSON: \(jsonString.prefix(500))...")
            }
            
            // OpenSearch returns: [query, [titles], [descriptions], [urls]]
            guard let json = try? JSONSerialization.jsonObject(with: data) as? [Any] else {
                print("❌ Failed to parse JSON as array")
                throw IMSLPError.decodingError
            }
            
            print("📋 JSON array count: \(json.count)")
            
            guard json.count >= 2 else {
                print("❌ JSON array too short: \(json.count)")
                throw IMSLPError.decodingError
            }
            
            guard let titles = json[1] as? [String] else {
                print("❌ Failed to extract titles array")
                print("📋 Element [1] type: \(type(of: json[1]))")
                throw IMSLPError.decodingError
            }
            
            print("✅ Found \(titles.count) titles")
            
            // URLs might be at index 3, but let's make it optional
            var urls: [String] = []
            if json.count >= 4, let urlArray = json[3] as? [String] {
                urls = urlArray
            } else {
                // Generate placeholder URLs if not provided
                urls = titles.map { title in
                    let encoded = title.addingPercentEncoding(withAllowedCharacters: .urlPathAllowed) ?? title
                    return "https://imslp.org/wiki/\(encoded)"
                }
            }
            
            let results = zip(titles, urls).map { title, url in
                SearchResult(pageTitle: title, pageURL: url)
            }
            
            print("✅ Returning \(results.count) results")
            return results
            
        } catch let error as URLError {
            print("❌ URL Error: \(error.localizedDescription)")
            print("   Code: \(error.code)")
            throw IMSLPError.networkError(error)
        } catch {
            print("❌ Unexpected error: \(error)")
            throw error
        }
    }
    
    /// Get full metadata for a specific piece
    func getPieceMetadata(pageTitle: String) async throws -> APIPiece {
        var components = URLComponents(string: baseURL)!
        components.queryItems = [
            URLQueryItem(name: "action", value: "parse"),
            URLQueryItem(name: "page", value: pageTitle),
            URLQueryItem(name: "prop", value: "text|categories|displaytitle"),
            URLQueryItem(name: "format", value: "json")
        ]
        
        guard let url = components.url else {
            throw IMSLPError.invalidURL
        }
        
        print("📄 Fetching metadata for: \(pageTitle)")
        
        var request = URLRequest(url: url)
        request.timeoutInterval = 15.0
        
        let (data, response) = try await URLSession.shared.data(for: request)
        
        guard let httpResponse = response as? HTTPURLResponse,
              (200...299).contains(httpResponse.statusCode) else {
            throw IMSLPError.invalidResponse
        }
        
        // Check for API error
        if let errorResponse = try? JSONDecoder().decode(ErrorResponse.self, from: data) {
            print("❌ API Error: \(errorResponse.error.info)")
            throw IMSLPError.invalidResponse
        }
        
        let parseResponse = try JSONDecoder().decode(ParseResponse.self, from: data)
        
        // Extract metadata from the response
        let metadata = extractMetadata(from: parseResponse, pageTitle: pageTitle)
        
        // Try to fetch composer info, but don't fail if unavailable
        var composerInfo: ComposerInfo?
        if let composerName = metadata.composerName {
            do {
                composerInfo = try await getComposerInfo(composerName: composerName)
            } catch {
                print("⚠️ Composer info unavailable, continuing without it")
                composerInfo = nil
            }
        }
        
        return createAPIPiece(from: metadata, composerInfo: composerInfo)
    }
    
    /// Get composer biographical information
    func getComposerInfo(composerName: String) async throws -> ComposerInfo {
        // Check cache first
        if let cached = composerCache[composerName] {
            print("📦 Using cached composer info for: \(composerName)")
            return cached
        }
        
        var components = URLComponents(string: baseURL)!
        components.queryItems = [
            URLQueryItem(name: "action", value: "parse"),
            URLQueryItem(name: "page", value: composerName),
            URLQueryItem(name: "prop", value: "text|categories"),
            URLQueryItem(name: "format", value: "json")
        ]
        
        guard let url = components.url else {
            throw IMSLPError.invalidURL
        }
        
        print("👤 Fetching composer info: \(composerName)")
        
        do {
            var request = URLRequest(url: url)
            request.timeoutInterval = 10.0
            
            let (data, response) = try await URLSession.shared.data(for: request)
            
            guard let httpResponse = response as? HTTPURLResponse,
                  (200...299).contains(httpResponse.statusCode) else {
                throw IMSLPError.invalidResponse
            }
            
            // Check if response contains an error
            if let errorResponse = try? JSONDecoder().decode(ErrorResponse.self, from: data) {
                print("⚠️ Composer page error: \(errorResponse.error.info)")
                throw IMSLPError.composerNotFound
            }
            
            let parseResponse = try JSONDecoder().decode(ParseResponse.self, from: data)
            let composerInfo = extractComposerInfo(from: parseResponse, composerName: composerName)
            
            // Cache the result
            composerCache[composerName] = composerInfo
            
            print("✅ Got composer info: \(composerInfo.birth ?? "?")–\(composerInfo.death ?? "?")")
            return composerInfo
            
        } catch {
            print("⚠️ Could not fetch composer info for \(composerName): \(error)")
            throw IMSLPError.composerNotFound
        }
    }
    
    // MARK: - Private Helpers
    
    private func extractMetadata(from response: ParseResponse, pageTitle: String) -> PieceMetadata {
        let parse = response.parse
        
        let composerName = extractComposerFromTitle(pageTitle)
        let period = extractPeriod(from: parse.categories)
        let year = extractYear(from: parse.categories)
        let instrumentation = extractInstrumentation(from: parse.categories)
        let genre = extractGenre(from: parse.categories)
        let infobox = parseInfobox(from: parse.text.content)
        let cleanTitle = extractCleanTitle(pageTitle)
        
        // Prefer infobox data over category data
        let finalYear = infobox?.year ?? year
        let finalInstrumentation = infobox?.instrumentation ?? instrumentation
        let finalPeriod = infobox?.composerPeriod ?? period
        let finalGenre = infobox?.pieceStyle ?? genre
        
        return PieceMetadata(
            pageTitle: pageTitle,
            displayTitle: parse.displaytitle,
            cleanTitle: infobox?.workTitle ?? cleanTitle,
            composerName: composerName,
            period: finalPeriod,
            year: finalYear,
            instrumentation: finalInstrumentation,
            genre: finalGenre,
            key: infobox?.key,
            opusNumber: infobox?.opus,
            subtitle: infobox?.alternativeTitle,
            firstPerformance: infobox?.firstPerformance,
            firstPublication: infobox?.firstPublication,
            pieceStyle: infobox?.pieceStyle,
            extraInformation: infobox?.extraInformation
        )
    }
    
    private func extractComposerInfo(from response: ParseResponse, composerName: String) -> ComposerInfo {
        let html = response.parse.text.content
        let categories = response.parse.categories
        
        // Extract birth/death years from HTML
        let birth = extractYear(from: html, pattern: #"<span[^>]*class="[^"]*birth[^"]*"[^>]*>(\d{4})</span>"#)
        let death = extractYear(from: html, pattern: #"<span[^>]*class="[^"]*death[^"]*"[^>]*>(\d{4})</span>"#)
        
        // Extract period from categories
        let period = extractPeriod(from: categories)
        
        // Extract nationality from categories (e.g., "German composers")
        let nationality = extractNationality(from: categories)
        
        return ComposerInfo(
            name: composerName,
            birth: birth,
            death: death,
            period: period,
            nationality: nationality
        )
    }
    
    private func extractComposerFromTitle(_ title: String) -> String? {
        // Format: "Work Title (Composer, Name)"
        guard let start = title.lastIndex(of: "("),
              let end = title.lastIndex(of: ")") else {
            return nil
        }
        
        let composerPart = title[title.index(after: start)..<end]
        return String(composerPart).trimmingCharacters(in: .whitespaces)
    }
    
    private func extractCleanTitle(_ title: String) -> String {
        // Remove composer part: "Piano Sonata No.14 (Beethoven, Ludwig van)" → "Piano Sonata No.14"
        if let parenIndex = title.lastIndex(of: "(") {
            return String(title[..<parenIndex]).trimmingCharacters(in: .whitespaces)
        }
        return title
    }
    
    private func extractPeriod(from categories: [Category]) -> String? {
        let periodMapping: [String: String] = [
            "Baroque style": "Baroque",
            "Classical style": "Classical",
            "Romantic style": "Romantic",
            "Modern style": "Modern",
            "Renaissance style": "Renaissance",
            "Medieval style": "Medieval",
            "Impressionist style": "Impressionist"
        ]
        
        for category in categories {
            if let period = periodMapping[category.name] {
                return period
            }
        }
        return nil
    }
    
    private func extractYear(from categories: [Category]) -> String? {
        // Look for categories like "1801 compositions" or "1800s compositions"
        for category in categories {
            let name = category.name
            if name.contains("compositions") {
                // Extract year: "1801 compositions" → "1801"
                let components = name.components(separatedBy: " ")
                if let yearString = components.first,
                   let year = Int(yearString),
                   year > 1000 && year < 2100 {
                    return yearString
                }
            }
        }
        return nil
    }
    
    private func extractInstrumentation(from categories: [Category]) -> [String] {
        var instruments: [String] = []
        
        for category in categories {
            let name = category.name
            // Categories like "For piano", "For violin", "For orchestra"
            if name.hasPrefix("For ") {
                let instrument = name.replacingOccurrences(of: "For ", with: "")
                instruments.append(instrument)
            }
        }
        
        return instruments
    }
    
    private func extractGenre(from categories: [Category]) -> String? {
        let genres = ["Sonatas", "Symphonies", "Concertos", "Quartets", "Trios",
                      "Preludes", "Études", "Nocturnes", "Waltzes", "Mazurkas"]
        
        for category in categories {
            if genres.contains(category.name) {
                return category.name
            }
        }
        return nil
    }
    
    private func parseInfobox(from html: String) -> InfoboxData? {
        var workTitle: String?
        var alternativeTitle: String?
        var key: String?
        var opus: String?
        var year: String?
        var firstPerformance: String?
        var firstPublication: String?
        var composerPeriod: String?
        var pieceStyle: String?
        var instrumentation: [String] = []
        var extraInformation: String?
        
        print("\n📋 Starting infobox extraction...")
        print("   HTML length: \(html.count) characters")
        
        // Function to find value after a header in table
        func findTableValue(header: String, allowEmpty: Bool = false) -> String? {
            print("🔍 Searching for: '\(header)'")
            
            // Split into lines for easier searching
            let lines = html.components(separatedBy: "\n")
            
            for (index, line) in lines.enumerated() {
                // Remove all HTML tags from the line to check if it contains our header text
                let strippedLine = line.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
                
                // Check if the stripped line contains our header (case-sensitive, but flexible spacing)
                if strippedLine.contains(header) {
                    // Also check that the original line has a <th> tag (to avoid false matches in content)
                    if !line.contains("<th") {
                        continue
                    }
                    
                    print("   📍 Found header at line \(index)")
                    
                    // DEBUG: Show the context around this line
                    print("   📄 Line content: \(line.prefix(150))...")
                    if index + 1 < lines.count {
                        print("   📄 Next line: \(lines[index + 1].prefix(150))...")
                    }
                    if index + 2 < lines.count {
                        print("   📄 Line +2: \(lines[index + 2].prefix(150))...")
                    }
                    
                    // Strategy 1: Look for <td> in same line
                    if let tdRange = line.range(of: "<td[^>]*>(.*?)</td>", options: .regularExpression) {
                        let tdContent = String(line[tdRange])
                        let cleaned = cleanHTMLText(tdContent)
                        
                        if !cleaned.isEmpty || allowEmpty {
                            print("   ✅ Found (same line): '\(cleaned.prefix(100))'")
                            return cleaned
                        }
                    }
                    
                    // Strategy 2: Look for content in next lines until we hit another <th> or </tr>
                    var collectedContent = ""
                    var foundContent = false
                    
                    for offset in 1...10 {
                        guard index + offset < lines.count else { break }
                        let searchLine = lines[index + offset]
                        
                        // Stop if we hit another header or end of row
                        if searchLine.contains("<th") || searchLine.contains("</tr>") {
                            break
                        }
                        
                        // Look for any content between tags or in <td>
                        if searchLine.contains("<td") {
                            // Extract everything between <td...> and </td>
                            var tempLine = searchLine
                            
                            // Remove opening <td> tag
                            if let tdStart = tempLine.range(of: "<td[^>]*>", options: .regularExpression) {
                                tempLine.removeSubrange(tempLine.startIndex..<tdStart.upperBound)
                            }
                            
                            // Remove closing </td> tag
                            if let tdEnd = tempLine.range(of: "</td>") {
                                tempLine.removeSubrange(tdEnd.lowerBound..<tempLine.endIndex)
                            }
                            
                            let cleaned = cleanHTMLText(tempLine)
                            if !cleaned.isEmpty {
                                collectedContent += (collectedContent.isEmpty ? "" : " ") + cleaned
                                foundContent = true
                            }
                        }
                    }
                    
                    if foundContent && (!collectedContent.isEmpty || allowEmpty) {
                        print("   ✅ Found (multi-line): '\(collectedContent.prefix(100))'")
                        return collectedContent
                    }
                    
                    print("   ❌ Could not extract value")
                }
            }
            
            print("   ❌ Header not found in HTML")
            return nil
        }
        
        // Extract all fields
        print("\n🔎 Extracting fields...")
        
        workTitle = findTableValue(header: "Work Title")
        
        alternativeTitle = findTableValue(header: "Alternative Title", allowEmpty: true)
        
        year = findTableValue(header: "Year/Date of Composition")
        
        firstPerformance = findTableValue(header: "First Performance")
        
        firstPublication = findTableValue(header: "First Publication")
        
        opus = findTableValue(header: "Opus/Catalogue Number")
        
        composerPeriod = findTableValue(header: "Composer Time Period")
        
        pieceStyle = findTableValue(header: "Piece Style")
        
        if let instrValue = findTableValue(header: "Instrumentation") {
            instrumentation = instrValue
                .components(separatedBy: CharacterSet(charactersIn: ";,"))
                .map { cleanHTMLText($0) }
                .filter { !$0.isEmpty }
        }
        
        extraInformation = findTableValue(header: "Extra Information")
        
        // Key signature - check for actual musical keys
        if let keyValue = findTableValue(header: "Key") {
            // Only keep if it looks like a musical key (contains major/minor or specific note names)
            let lowercased = keyValue.lowercased()
            if lowercased.contains("major") ||
                lowercased.contains("minor") ||
                keyValue.range(of: "[A-G][♯♭]?", options: .regularExpression) != nil {
                key = keyValue
            }
        }
        
        print("\n📊 Extraction results:")
        print("   Work Title: \(workTitle ?? "none")")
        print("   Alternative Title: \(alternativeTitle ?? "none")")
        print("   Year: \(year ?? "none")")
        print("   First Performance: \(firstPerformance ?? "none")")
        print("   First Publication: \(firstPublication ?? "none")")
        print("   Opus: \(opus ?? "none")")
        print("   Composer Period: \(composerPeriod ?? "none")")
        print("   Piece Style: \(pieceStyle ?? "none")")
        print("   Instrumentation: \(instrumentation.joined(separator: ", "))")
        print("   Key: \(key ?? "none")")
        print("   Extra Info: \(extraInformation?.prefix(50) ?? "none")...")
        
        return InfoboxData(
            workTitle: workTitle,
            alternativeTitle: alternativeTitle,
            key: key,
            opus: opus,
            year: year,
            firstPerformance: firstPerformance,
            firstPublication: firstPublication,
            composerPeriod: composerPeriod,
            pieceStyle: pieceStyle,
            instrumentation: instrumentation,
            extraInformation: extraInformation
        )
    }
    
    private func extractYear(from html: String, pattern: String) -> String? {
        guard let regex = try? NSRegularExpression(pattern: pattern, options: []),
              let match = regex.firstMatch(in: html, range: NSRange(html.startIndex..., in: html)),
              match.numberOfRanges > 1 else {
            return nil
        }
        
        let yearRange = match.range(at: 1)
        guard let range = Range(yearRange, in: html) else { return nil }
        
        return String(html[range])
    }
    
    private func extractNationality(from categories: [Category]) -> String? {
        // Categories like "German composers", "Austrian composers"
        for category in categories {
            if category.name.hasSuffix("composers") {
                return category.name.replacingOccurrences(of: " composers", with: "")
            }
        }
        return nil
    }
    
    private func createAPIPiece(from metadata: PieceMetadata, composerInfo: ComposerInfo?) -> APIPiece {
        return APIPiece(
            id: metadata.pageTitle,
            title: metadata.cleanTitle,
            subtitle: metadata.subtitle,
            genre: metadata.genre,
            popular: nil,
            recommended: nil,
            composerName: metadata.composerName ?? "Unknown Composer",
            composerBirth: composerInfo?.birth,
            composerDeath: composerInfo?.death,
            composerPeriod: composerInfo?.period ?? metadata.period,
            composerNationality: composerInfo?.nationality,
            compositionYear: metadata.year,
            key: metadata.key,
            opusNumber: metadata.opusNumber,
            instrumentation: metadata.instrumentation,
            firstPerformance: metadata.firstPerformance,
            firstPublication: metadata.firstPublication,
            pieceStyle: metadata.pieceStyle,
            extraInformation: metadata.extraInformation
        )
    }
    
    // Helper to extract text from HTML tags and clean it
    private func cleanHTMLText(_ text: String) -> String {
        var cleaned = text
        
        // Strip ALL HTML tags
        cleaned = cleaned.replacingOccurrences(of: "<[^>]+>", with: "", options: .regularExpression)
        
        // Decode HTML entities
        cleaned = cleaned.replacingOccurrences(of: "&nbsp;", with: " ")
        cleaned = cleaned.replacingOccurrences(of: "&#160;", with: " ")
        cleaned = cleaned.replacingOccurrences(of: "&amp;", with: "&")
        cleaned = cleaned.replacingOccurrences(of: "&lt;", with: "<")
        cleaned = cleaned.replacingOccurrences(of: "&gt;", with: ">")
        cleaned = cleaned.replacingOccurrences(of: "&#39;", with: "'")
        cleaned = cleaned.replacingOccurrences(of: "&quot;", with: "\"")
        cleaned = cleaned.replacingOccurrences(of: "&#8211;", with: "–")
        cleaned = cleaned.replacingOccurrences(of: "&#8212;", with: "—")
        cleaned = cleaned.replacingOccurrences(of: "&#233;", with: "é")
        cleaned = cleaned.replacingOccurrences(of: "&#251;", with: "û")
        
        // Clean up whitespace
        cleaned = cleaned.replacingOccurrences(of: "\\s+", with: " ", options: .regularExpression)
        cleaned = cleaned.trimmingCharacters(in: .whitespacesAndNewlines)
        
        return cleaned
    }
}

// MARK: - Supporting Types

struct SearchResult: Identifiable {
    let id = UUID()
    let pageTitle: String
    let pageURL: String
}

struct PieceMetadata {
    let pageTitle: String
    let displayTitle: String
    let cleanTitle: String
    let composerName: String?
    let period: String?
    let year: String?
    let instrumentation: [String]
    let genre: String?
    let key: String?
    let opusNumber: String?
    let subtitle: String?
    let firstPerformance: String?
    let firstPublication: String?
    let pieceStyle: String?
    let extraInformation: String?
}

struct ComposerInfo {
    let name: String
    let birth: String?
    let death: String?
    let period: String?
    let nationality: String?
}

struct InfoboxData {
    let workTitle: String?
    let alternativeTitle: String?
    let key: String?
    let opus: String?
    let year: String?
    let firstPerformance: String?
    let firstPublication: String?
    let composerPeriod: String?
    let pieceStyle: String?
    let instrumentation: [String]?
    let extraInformation: String?
}

// MARK: - API Response Models

struct ParseResponse: Codable {
    let parse: ParseData
}

struct ParseData: Codable {
    let title: String
    let displaytitle: String
    let categories: [Category]
    let text: TextContent
}

struct Category: Codable {
    let name: String
    
    enum CodingKeys: String, CodingKey {
        case name = "*"
    }
}

struct TextContent: Codable {
    let content: String
    
    enum CodingKeys: String, CodingKey {
        case content = "*"
    }
}
