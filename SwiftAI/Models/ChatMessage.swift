//
//  ChatMessage.swift
//  SwiftAI
//
//  Created on 05/10/2025.
//

import Foundation
import SwiftUI
import OpenAI

struct ChatMessage: Identifiable, Equatable {
    let id: String
    let role: ChatQuery.ChatCompletionMessageParam.Role
    var content: String
    let imageData: Data?
    let createdAt: Date
    
    init(
        id: String = UUID().uuidString,
        role: ChatQuery.ChatCompletionMessageParam.Role,
        content: String,
        imageData: Data? = nil,
        createdAt: Date = Date()
    ) {
        self.id = id
        self.role = role
        self.content = content
        self.imageData = imageData
        self.createdAt = createdAt
    }
    
    static func == (lhs: ChatMessage, rhs: ChatMessage) -> Bool {
        lhs.id == rhs.id && lhs.content == rhs.content
    }
}
