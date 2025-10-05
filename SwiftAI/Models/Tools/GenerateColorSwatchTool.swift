////
////  GenerateColorSwatchTool.swift
////  SwiftAI
////
////  Created by Zabir Raihan on 05/10/2025.
////
//
//import Foundation
//import UIKit
//
//struct GenerateColorSwatchTool: Tool {
//    let name = "generate_color_swatch"
//    let description = "Generates a color swatch image from RGB values."
//    let parameters: [String: Any] = [
//        "type": "object",
//        "properties": [
//            "red": [
//                "type": "number",
//                "description": "Red component (0-255)",
//                "minimum": 0,
//                "maximum": 255
//            ],
//            "green": [
//                "type": "number",
//                "description": "Green component (0-255)",
//                "minimum": 0,
//                "maximum": 255
//            ],
//            "blue": [
//                "type": "number",
//                "description": "Blue component (0-255)",
//                "minimum": 0,
//                "maximum": 255
//            ]
//        ],
//        "required": ["red", "green", "blue"]
//    ]
//    
//    func executeTool(arguments: String) -> ToolResult {
//        // Parse arguments
//        guard let data = arguments.data(using: .utf8),
//              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
//              let red = json["red"] as? Double,
//              let green = json["green"] as? Double,
//              let blue = json["blue"] as? Double else {
//            return ToolResult(text: "Error: Invalid arguments")
//        }
//        
//        // Validate ranges
//        guard (0...255).contains(red),
//              (0...255).contains(green),
//              (0...255).contains(blue) else {
//            return ToolResult(text: "Error: RGB values must be between 0 and 255")
//        }
//        
//        // Generate color swatch image
//        let size = CGSize(width: 200, height: 100)
//        let color = UIColor(
//            red: CGFloat(red) / 255.0,
//            green: CGFloat(green) / 255.0,
//            blue: CGFloat(blue) / 255.0,
//            alpha: 1.0
//        )
//        
//        let renderer = UIGraphicsImageRenderer(size: size)
//        let image = renderer.image { context in
//            color.setFill()
//            context.fill(CGRect(origin: .zero, size: size))
//        }
//        
//        let imageData = image.pngData()
//        let hexColor = String(format: "#%02X%02X%02X", Int(red), Int(green), Int(blue))
//        
//        return ToolResult(
//            text: "Generated color swatch: \(hexColor) (RGB: \(Int(red)), \(Int(green)), \(Int(blue)))",
//            data: imageData
//        )
//    }
//}
