//
//  QuoteService.swift
//  FitTrack pro IOS application
//
//  Service for fetching motivational quotes from ZenQuotes API
//

import Foundation

/**
 * Quote Model
 *
 * Represents a motivational quote from the API
 */
struct Quote: Codable, Identifiable {
    let id = UUID()
    let q: String  // Quote text
    let a: String  // Author
    let h: String? // HTML formatted quote
    
    /// User-friendly quote text
    var text: String { q }
    
    /// Author name
    var author: String { a }
    
    enum CodingKeys: String, CodingKey {
        case q, a, h
    }
}

/**
 * Quote Service
 *
 * Handles fetching motivational quotes from ZenQuotes REST API.
 * Separated from views for clean architecture.
 *
 * ## API Details
 * - Base URL: https://zenquotes.io/api
 * - No API key required (free tier)
 * - Rate limit: 5 requests per 30 seconds
 *
 * ## Usage Example
 * ```swift
 * QuoteService.shared.fetchRandomQuote { result in
 *     switch result {
 *     case .success(let quote):
 *         print("\(quote.text) - \(quote.author)")
 *     case .failure(let error):
 *         print("Error: \(error.localizedDescription)")
 *     }
 * }
 * ```
 */
class QuoteService {
    
    /// Shared singleton instance
    static let shared = QuoteService()
    
    /// Network service for API calls
    private let networkService = NetworkService.shared
    
    /// Cache for the most recent quote to avoid excessive API calls
    private var cachedQuote: Quote?
    private var lastFetchTime: Date?
    private let cacheExpirationInterval: TimeInterval = 300 // 5 minutes
    
    /// Private initializer for singleton
    private init() {}
    
    // MARK: - Public API Methods
    
    /**
     * Fetch today's quote
     *
     * Returns the quote of the day from ZenQuotes API.
     *
     * - Parameter completion: Completion handler with Result containing Quote or NetworkError
     */
    func fetchTodayQuote(completion: @escaping (Result<Quote, NetworkError>) -> Void) {
        let urlString = "\(APIConfiguration.ZenQuotes.baseURL)\(APIConfiguration.ZenQuotes.todayEndpoint)"
        
        networkService.fetch([Quote].self, from: urlString) { result in
            switch result {
            case .success(let quotes):
                if let quote = quotes.first {
                    self.cachedQuote = quote
                    self.lastFetchTime = Date()
                    completion(.success(quote))
                } else {
                    completion(.failure(.noData))
                }
            case .failure(let error):
                // If API fails, return cached quote or default
                if let cached = self.cachedQuote {
                    completion(.success(cached))
                } else {
                    completion(.failure(error))
                }
            }
        }
    }
    
    /**
     * Fetch a random motivational quote
     *
     * Returns a random quote from ZenQuotes API.
     * Uses caching to avoid hitting rate limits.
     *
     * - Parameter completion: Completion handler with Result
     */
    func fetchRandomQuote(completion: @escaping (Result<Quote, NetworkError>) -> Void) {
        // Check cache first
        if let cached = cachedQuote,
           let lastFetch = lastFetchTime,
           Date().timeIntervalSince(lastFetch) < cacheExpirationInterval {
            completion(.success(cached))
            return
        }
        
        let urlString = "\(APIConfiguration.ZenQuotes.baseURL)\(APIConfiguration.ZenQuotes.randomEndpoint)"
        
        networkService.fetch([Quote].self, from: urlString) { result in
            switch result {
            case .success(let quotes):
                if let quote = quotes.first {
                    self.cachedQuote = quote
                    self.lastFetchTime = Date()
                    completion(.success(quote))
                } else {
                    completion(.failure(.noData))
                }
            case .failure(let error):
                // Return cached quote if available, otherwise return error
                if let cached = self.cachedQuote {
                    completion(.success(cached))
                } else {
                    completion(.failure(error))
                }
            }
        }
    }
    
    /**
     * Fetch a random quote with automatic fallback
     *
     * Attempts to fetch from API, falls back to local quotes if API fails.
     *
     * - Parameter completion: Completion handler that always returns a quote
     */
    func fetchQuoteWithFallback(completion: @escaping (Quote) -> Void) {
        fetchRandomQuote { result in
            switch result {
            case .success(let quote):
                completion(quote)
            case .failure:
                // Fallback to local quotes
                completion(self.getLocalFallbackQuote())
            }
        }
    }
    
    // MARK: - Private Helper Methods
    
    /**
     * Get a fallback quote from local storage
     *
     * Used when API is unavailable or rate limited.
     *
     * - Returns: A local motivational quote
     */
    private func getLocalFallbackQuote() -> Quote {
        let localQuotes = [
            ("The only bad workout is the one that didn't happen.", "Unknown"),
            ("Your body can do it. It's your mind you have to convince.", "Unknown"),
            ("Fitness is not about being better than someone else. It's about being better than you used to be.", "Unknown"),
            ("The groundwork for all happiness is good health.", "Leigh Hunt"),
            ("Take care of your body. It's the only place you have to live.", "Jim Rohn"),
            ("Strength does not come from physical capacity. It comes from an indomitable will.", "Mahatma Gandhi"),
            ("The only way to finish is to start.", "Unknown"),
            ("Success is the sum of small efforts repeated day in and day out.", "Robert Collier")
        ]
        
        let randomQuote = localQuotes.randomElement() ?? localQuotes[0]
        
        // Create a Quote object from local data
        // Since Quote expects JSON keys q, a, h, we need to create it differently
        return createLocalQuote(text: randomQuote.0, author: randomQuote.1)
    }
    
    /**
     * Create a local quote object
     *
     * Helper to create Quote objects from local data.
     */
    private func createLocalQuote(text: String, author: String) -> Quote {
        // Create JSON data and decode it to match the API structure
        let jsonString = """
        {
            "q": "\(text)",
            "a": "\(author)",
            "h": null
        }
        """
        
        if let data = jsonString.data(using: .utf8),
           let quote = try? JSONDecoder().decode(Quote.self, from: data) {
            return quote
        }
        
        // Ultimate fallback
        fatalError("Failed to create local quote")
    }
}

