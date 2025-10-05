//
//  ChatMessage.swift
//  SwiftAI
//
//  Created on 05/10/2025.
//

import Foundation
import SwiftUI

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
}
