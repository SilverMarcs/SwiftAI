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
    case tool
}

enum MessageContentType: String, Codable {
    case text
    case imageUrl = "image_url"
}

struct MessageContent: Codable {
    var type: MessageContentType
    var text: String?
    var image_url: ImageURL?
    
    struct ImageURL: Codable {
        let url: String
        let detail: String?
    }
    
    init(text: String) {
        self.type = .text
        self.text = text
        self.image_url = nil
    }
    
    init(image: ImageURL) {
        self.type = .imageUrl
        self.text = nil
        self.image_url = image
    }
}

struct ChatRequestMessage: Codable {
    let role: MessageRole
    let content: [MessageContent]
}
