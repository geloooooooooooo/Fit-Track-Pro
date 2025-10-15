//
//  NetworkService.swift
//  FitTrack pro IOS application
//
//  Generic network service for REST API calls
//

import Foundation

/**
 * Network Service
 *
 * Generic networking layer that handles REST API calls using URLSession.
 * Provides type-safe JSON decoding and error handling.
 *
 * ## Features
 * - Generic response decoding
 * - Comprehensive error handling
 * - Timeout configuration
 * - Support for different HTTP methods
 *
 * ## Usage Example
 * ```swift
 * let service = NetworkService()
 * service.fetch(Quote.self, from: url) { result in
 *     switch result {
 *     case .success(let quote):
 *         print(quote.text)
 *     case .failure(let error):
 *         print(error.localizedDescription)
 *     }
 * }
 * ```
 */
class NetworkService {
    
    /// Shared singleton instance
    static let shared = NetworkService()
    
    /// URL session with custom configuration
    private let session: URLSession
    
    /// Private initializer for singleton
    private init() {
        let configuration = URLSessionConfiguration.default
        configuration.timeoutIntervalForRequest = APIConfiguration.Timeouts.standard
        configuration.timeoutIntervalForResource = APIConfiguration.Timeouts.long
        self.session = URLSession(configuration: configuration)
    }
    
    // MARK: - Generic Fetch Methods
    
    /**
     * Fetch data from a URL and decode it to the specified type
     *
     * - Parameters:
     *   - type: The type to decode the response into
     *   - url: The URL to fetch from
     *   - completion: Completion handler with Result containing decoded data or error
     */
    func fetch<T: Decodable>(_ type: T.Type, from url: URL, completion: @escaping (Result<T, NetworkError>) -> Void) {
        let task = session.dataTask(with: url) { data, response, error in
            // Handle network errors
            if let error = error {
                DispatchQueue.main.async {
                    completion(.failure(.networkError(error)))
                }
                return
            }
            
            // Validate HTTP response
            guard let httpResponse = response as? HTTPURLResponse else {
                DispatchQueue.main.async {
                    completion(.failure(.invalidResponse))
                }
                return
            }
            
            // Check status code
            guard (200...299).contains(httpResponse.statusCode) else {
                DispatchQueue.main.async {
                    completion(.failure(.httpError(statusCode: httpResponse.statusCode)))
                }
                return
            }
            
            // Validate data
            guard let data = data else {
                DispatchQueue.main.async {
                    completion(.failure(.noData))
                }
                return
            }
            
            // Decode JSON
            do {
                let decoder = JSONDecoder()
                decoder.keyDecodingStrategy = .convertFromSnakeCase
                let decoded = try decoder.decode(T.self, from: data)
                DispatchQueue.main.async {
                    completion(.success(decoded))
                }
            } catch {
                DispatchQueue.main.async {
                    completion(.failure(.decodingError(error)))
                }
            }
        }
        
        task.resume()
    }
    
    /**
     * Fetch data from a URL string
     *
     * - Parameters:
     *   - type: The type to decode the response into
     *   - urlString: The URL string to fetch from
     *   - completion: Completion handler with Result
     */
    func fetch<T: Decodable>(_ type: T.Type, from urlString: String, completion: @escaping (Result<T, NetworkError>) -> Void) {
        guard let url = URL(string: urlString) else {
            completion(.failure(.invalidURL))
            return
        }
        fetch(type, from: url, completion: completion)
    }
}

// MARK: - Network Error Types

/**
 * Network Error
 *
 * Comprehensive error types for network operations
 */
enum NetworkError: LocalizedError {
    case invalidURL
    case networkError(Error)
    case invalidResponse
    case httpError(statusCode: Int)
    case noData
    case decodingError(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidURL:
            return "Invalid URL provided"
        case .networkError(let error):
            return "Network error: \(error.localizedDescription)"
        case .invalidResponse:
            return "Invalid server response"
        case .httpError(let statusCode):
            return "HTTP error with status code: \(statusCode)"
        case .noData:
            return "No data received from server"
        case .decodingError(let error):
            return "Failed to decode response: \(error.localizedDescription)"
        }
    }
}

