//
//  ChatMessage.swift
//  SwiftAI
//
//  Created on 05/10/2025.
//

import Foundation
import SwiftUI
import OpenAI

struct ChatMessage: Identifiable, Equatable, Hashable {
    let id: UUID = UUID()
    let role: MessageRole
    var content: String
    let imageData: Data?
    let createdAt: Date
    
    init(
        role: MessageRole,
        content: String,
        imageData: Data? = nil,
        createdAt: Date = Date()
    ) {
        self.role = role
        self.content = content
        self.imageData = imageData
        self.createdAt = createdAt
    }
    
    mutating func appendContent(_ delta: String) {
        self.content += delta
    }
    
    func toAPIMessage() -> ChatRequestMessage? {
        switch role {
        case .system:
            return ChatRequestMessage(
                role: role,
                content: [MessageContent(text: content)]
            )
            
        case .user:
            if let imageData = imageData {
                let imageURL = OpenAIClient.imageDataURL(from: imageData)
                let parts: [MessageContent] = [
                    MessageContent(text: content),
                    MessageContent(image: MessageContent.ImageURL(url: imageURL, detail: "auto"))
                ]
                return ChatRequestMessage(role: role, content: parts)
            } else {
                return ChatRequestMessage(role: role, content: [MessageContent(text: content)])
            }
            
        case .assistant:
            return ChatRequestMessage(
                role: role,
                content: [MessageContent(text: content)]
            )
            
        case .tool:
            return nil
        }
    }
}
