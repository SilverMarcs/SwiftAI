//
//  ToolCall.swift
//  SwiftAI
//
//  Created on 05/10/2025.
//

import Foundation
import UIKit

// MARK: - Tool Type

enum ToolType: String, Codable {
    case imageGenerate = "generate_image"
    case imageEdit = "edit_image"
}

// MARK: - Tool Call Models

struct ToolCall: Identifiable, Equatable, Hashable, Codable {
    let id: String
    let name: String
    let arguments: String
    var result: String?
    var resultData: [Data]
    
    var toolType: ToolType? {
        ToolType(rawValue: name)
    }
    
    init(id: String, name: String, arguments: String, result: String? = nil, resultData: [Data] = []) {
        self.id = id
        self.name = name
        self.arguments = arguments
        self.result = result
        self.resultData = resultData
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: ToolCall, rhs: ToolCall) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Tool Result

struct ToolResult {
    let text: String
    let data: [Data]
    
    init(text: String, data: [Data] = []) {
        self.text = text
        self.data = data
    }
}

// MARK: - Tool Protocol

protocol Tool {
    var name: String { get }
    var description: String { get }
    var parameters: [String: Any] { get }
    var requiresAIFollowup: Bool { get }
    var toolType: ToolType { get }
    
    func executeTool(arguments: String, messages: [ChatMessage]) async -> ToolResult
}

extension Tool {
    // Default: most tools don't need AI follow-up
    var requiresAIFollowup: Bool { false }
    
    // Default implementation for tools that don't need message history
    func executeTool(arguments: String) async -> ToolResult {
        await executeTool(arguments: arguments, messages: [])
    }
}

extension Tool {
    func toAPITool() -> ChatCompletionRequest.Tool {
        return ChatCompletionRequest.Tool(
            type: "function",
            function: ChatCompletionRequest.Tool.Function(
                name: name,
                description: description,
                parameters: parameters.mapValues { AnyCodable($0) }
            )
        )
    }
}

// MARK: - Tool Registry

struct ToolRegistry {
    static let allTools: [any Tool] = [
        ImageGenerateTool(),
        ImageEditTool()
    ]
    
    // Execute a tool by name with message history
    static func executeTool(name: String, arguments: String, messages: [ChatMessage] = []) async -> ToolResult {
        guard let tool = allTools.first(where: { $0.name == name }) else {
            return ToolResult(text: "Error: Tool '\(name)' not found")
        }
        return await tool.executeTool(arguments: arguments, messages: messages)
    }
    
    // Check if a tool requires AI follow-up
    static func requiresFollowup(toolName: String) -> Bool {
        return allTools.first(where: { $0.name == toolName })?.requiresAIFollowup ?? false
    }
}
