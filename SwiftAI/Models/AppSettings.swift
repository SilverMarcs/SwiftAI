//
//  AppSettings.swift
//  SwiftAI
//
//  Created on 05/10/2025.
//

import Foundation
import SwiftUI

@Observable
class AppSettings {
    var apiKey: String {
        didSet {
            UserDefaults.standard.set(apiKey, forKey: "apiKey")
        }
    }
    
    var baseURL: String {
        didSet {
            UserDefaults.standard.set(baseURL, forKey: "baseURL")
            // Parse host and basePath when baseURL changes
            parseBaseURL(baseURL)
        }
    }
    
    var model: String {
        didSet {
            UserDefaults.standard.set(model, forKey: "model")
        }
    }
    
    // Computed properties for OpenAI configuration
    private(set) var host: String = "api.openai.com"
    private(set) var basePath: String = "/v1"
    
    init() {
        self.apiKey = UserDefaults.standard.string(forKey: "apiKey") ?? ""
        self.baseURL = UserDefaults.standard.string(forKey: "baseURL") ?? "api.openai.com"
        self.model = UserDefaults.standard.string(forKey: "model") ?? "gpt-4o"
        parseBaseURL(self.baseURL)
    }
    
    private func parseBaseURL(_ url: String) {
        // Handle different URL formats
        let trimmedURL = url.trimmingCharacters(in: .whitespacesAndNewlines)
        
        if trimmedURL.contains("://") {
            // Full URL like https://openrouter.ai/api
            if let urlComponents = URLComponents(string: trimmedURL) {
                host = urlComponents.host ?? "api.openai.com"
                basePath = urlComponents.path.isEmpty ? "/v1" : urlComponents.path
            }
        } else if trimmedURL.contains("/") {
            // Host with path like openrouter.ai/api
            let components = trimmedURL.split(separator: "/", maxSplits: 1, omittingEmptySubsequences: true)
            if components.count >= 2 {
                host = String(components[0])
                basePath = "/" + components[1...].joined(separator: "/")
            } else {
                host = trimmedURL
                basePath = "/v1"
            }
        } else {
            // Just host like api.openai.com
            host = trimmedURL
            basePath = "/v1"
        }
        
        // Ensure basePath starts with /
        if !basePath.hasPrefix("/") {
            basePath = "/" + basePath
        }
    }
}
