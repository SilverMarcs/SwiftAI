//
//  MessageTypes.swift
//  SwiftAI
//
//  Created on 05/10/2025.
//

import Foundation

// MARK: - Message Types

enum MessageRole: String, Codable {
    case system
    case user
    case assistant
    case developer
    case tool
}

struct MessageContent: Codable {
    var type: String
    var text: String?
    var imageUrl: ImageURL?
    
    enum CodingKeys: String, CodingKey {
        case type
        case text
        case imageUrl = "image_url"
    }
    
    struct ImageURL: Codable {
        let url: String
        let detail: String?
    }
}

struct ChatRequestMessage: Codable {
    let role: MessageRole
    let content: [MessageContent]
}