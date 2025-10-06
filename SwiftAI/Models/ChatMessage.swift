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
    let imageDatas: [Data]
    var toolCalls: [ToolCall]
    let createdAt: Date
    
    init(
        role: MessageRole,
        content: String,
        imageDatas: [Data] = [],
        toolCalls: [ToolCall] = [],
        createdAt: Date = Date()
    ) {
        self.role = role
        self.content = content
        self.imageDatas = imageDatas
        self.toolCalls = toolCalls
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
            if !imageDatas.isEmpty {
                var parts: [MessageContent] = []
                if !content.isEmpty {
                    parts.append(MessageContent(text: content))
                }
                for imageData in imageDatas {
                    let imageURL = OpenAIClient.imageDataURL(from: imageData)
                    parts.append(MessageContent(image: MessageContent.ImageURL(url: imageURL, detail: "auto")))
                }
                return ChatRequestMessage(role: role, content: parts)
            } else {
                return ChatRequestMessage(role: role, content: [MessageContent(text: content)])
            }
            
        case .assistant:
            // Include tool calls in assistant messages if present
            if !toolCalls.isEmpty {
                return ChatRequestMessage(
                    role: role,
                    content: [MessageContent(text: content)],
                    toolCalls: toolCalls.map { tc in
                        ChatRequestMessage.ToolCallInfo(
                            id: tc.id,
                            type: "function",
                            function: ChatRequestMessage.ToolCallInfo.FunctionInfo(
                                name: tc.tool.rawValue,
                                arguments: tc.arguments
                            )
                        )
                    }
                )
            } else {
                return ChatRequestMessage(
                    role: role,
                    content: [MessageContent(text: content)]
                )
            }
            
        case .tool:
            // Tool result messages - one per tool call
            if let firstToolCall = toolCalls.first {
                return ChatRequestMessage(
                    role: role,
                    content: [MessageContent(text: firstToolCall.result?.text ?? "")],
                    toolCallId: firstToolCall.id
                )
            }
            return nil
        }
    }
}
