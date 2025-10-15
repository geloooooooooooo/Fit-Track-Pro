//
//  APIConfiguration.swift
//  FitTrack pro IOS application
//
//  API Configuration Management
//  Stores API endpoints and keys securely
//

import Foundation

/**
 * API Configuration
 *
 * Centralized configuration for all external API endpoints.
 * Keeps API keys and base URLs separate from business logic.
 *
 * ## Security Notes
 * - API keys are stored in Config.xcconfig (not committed to Git)
 * - Base URLs are configurable for different environments
 */
struct APIConfiguration {
    
    /// ZenQuotes API Configuration
    struct ZenQuotes {
        static let baseURL = "https://zenquotes.io/api"
        static let todayEndpoint = "/today"
        static let randomEndpoint = "/random"
    }
    
    /// Edamam Nutrition API Configuration
    struct Nutrition {
        // These should be loaded from Config.xcconfig or environment variables
        static let baseURL = "https://api.edamam.com/api/nutrition-data/v2"
        // In production, load from secure storage or environment
        // For now, using empty strings (API will be called without auth)
        static let apiKey = ""
        static let appId = ""
    }
    
    /// API Request timeout settings
    struct Timeouts {
        static let standard: TimeInterval = 30.0
        static let long: TimeInterval = 60.0
    }
}

