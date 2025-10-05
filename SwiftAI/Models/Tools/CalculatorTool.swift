////
////  CalculatorTool.swift
////  SwiftAI
////
////  Created by Zabir Raihan on 05/10/2025.
////
//
//import Foundation
//
//struct CalculatorTool: Tool {
//    let name = "calculator"
//    let description = "Performs basic arithmetic operations. Supports addition, subtraction, multiplication, and division."
//    let parameters: [String: Any] = [
//        "type": "object",
//        "properties": [
//            "operation": [
//                "type": "string",
//                "enum": ["add", "subtract", "multiply", "divide"],
//                "description": "The arithmetic operation to perform"
//            ],
//            "a": [
//                "type": "number",
//                "description": "The first number"
//            ],
//            "b": [
//                "type": "number",
//                "description": "The second number"
//            ]
//        ],
//        "required": ["operation", "a", "b"]
//    ]
//    
//    func executeTool(arguments: String) -> ToolResult {
//        // Parse arguments
//        guard let data = arguments.data(using: .utf8),
//              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
//              let operation = json["operation"] as? String,
//              let a = json["a"] as? Double,
//              let b = json["b"] as? Double else {
//            return ToolResult(text: "Error: Invalid arguments")
//        }
//        
//        // Perform calculation
//        let result: Double
//        switch operation {
//        case "add":
//            result = a + b
//        case "subtract":
//            result = a - b
//        case "multiply":
//            result = a * b
//        case "divide":
//            guard b != 0 else {
//                return ToolResult(text: "Error: Division by zero")
//            }
//            result = a / b
//        default:
//            return ToolResult(text: "Error: Unknown operation")
//        }
//        
//        return ToolResult(text: String(format: "%.2f", result))
//    }
//}
