//
//  ToolCall.swift
//  SwiftAI
//
//  Created on 05/10/2025.
//

import Foundation

// MARK: - Tool Call Models

struct ToolCall: Identifiable, Equatable, Hashable, Codable {
    let id: String
    let name: String
    let arguments: String
    var result: String?
    
    init(id: String, name: String, arguments: String, result: String? = nil) {
        self.id = id
        self.name = name
        self.arguments = arguments
        self.result = result
    }
    
    func hash(into hasher: inout Hasher) {
        hasher.combine(id)
    }
    
    static func == (lhs: ToolCall, rhs: ToolCall) -> Bool {
        lhs.id == rhs.id
    }
}

// MARK: - Tool Definition

struct Tool {
    let name: String
    let description: String
    let parameters: [String: Any]
    let handler: (String) -> String
    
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

// MARK: - Built-in Tools

struct ToolRegistry {
    static let allTools: [Tool] = [
        calculatorTool,
        getCurrentTimeTool
    ]
    
    // Simple calculator tool
    static let calculatorTool = Tool(
        name: "calculator",
        description: "Performs basic arithmetic operations. Supports addition, subtraction, multiplication, and division.",
        parameters: [
            "type": "object",
            "properties": [
                "operation": [
                    "type": "string",
                    "enum": ["add", "subtract", "multiply", "divide"],
                    "description": "The arithmetic operation to perform"
                ],
                "a": [
                    "type": "number",
                    "description": "The first number"
                ],
                "b": [
                    "type": "number",
                    "description": "The second number"
                ]
            ],
            "required": ["operation", "a", "b"]
        ]
    ) { argumentsJSON in
        // Parse arguments
        guard let data = argumentsJSON.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let operation = json["operation"] as? String,
              let a = json["a"] as? Double,
              let b = json["b"] as? Double else {
            return "Error: Invalid arguments"
        }
        
        // Perform calculation
        let result: Double
        switch operation {
        case "add":
            result = a + b
        case "subtract":
            result = a - b
        case "multiply":
            result = a * b
        case "divide":
            guard b != 0 else {
                return "Error: Division by zero"
            }
            result = a / b
        default:
            return "Error: Unknown operation"
        }
        
        return String(format: "%.2f", result)
    }
    
    // Get current time tool
    static let getCurrentTimeTool = Tool(
        name: "get_current_time",
        description: "Returns the current date and time in a specified timezone.",
        parameters: [
            "type": "object",
            "properties": [
                "timezone": [
                    "type": "string",
                    "description": "The timezone identifier (e.g., 'America/New_York', 'Europe/London'). Defaults to 'UTC' if not specified.",
                    "default": "UTC"
                ]
            ],
            "required": []
        ]
    ) { argumentsJSON in
        // Parse arguments
        let timezone: TimeZone
        if let data = argumentsJSON.data(using: .utf8),
           let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
           let timezoneStr = json["timezone"] as? String,
           let tz = TimeZone(identifier: timezoneStr) {
            timezone = tz
        } else {
            timezone = TimeZone(identifier: "UTC") ?? TimeZone.current
        }
        
        // Format current time
        let formatter = DateFormatter()
        formatter.timeZone = timezone
        formatter.dateFormat = "yyyy-MM-dd HH:mm:ss z"
        
        let currentTime = formatter.string(from: Date())
        return "Current time: \(currentTime)"
    }
    
    // Execute a tool by name
    static func executeTool(name: String, arguments: String) -> String {
        guard let tool = allTools.first(where: { $0.name == name }) else {
            return "Error: Tool '\(name)' not found"
        }
        return tool.handler(arguments)
    }
}
