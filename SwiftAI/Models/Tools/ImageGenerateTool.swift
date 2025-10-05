//
//  ImageGenerateTool.swift
//  SwiftAI
//
//  Created on 05/10/2025.
//

import Foundation
import UIKit

struct ImageGenerateTool: Tool {
    let name = "generate_image"
    let toolType: ToolType = .imageGenerate
    let description = "Generates an image from a text prompt using AI."
    let parameters: [String: Any] = [
        "type": "object",
        "properties": [
            "prompt": ["type": "string", "description": "Description of the image to generate"]
        ],
        "required": ["prompt"]
    ]
    
    let requiresAIFollowup: Bool = false
    
    func executeTool(arguments: String, messages: [ChatMessage]) async -> ToolResult {
        guard let data = arguments.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let prompt = json["prompt"] as? String else {
            return ToolResult(text: "Invalid prompt")
        }
        
        guard let apiKey = UserDefaults.standard.string(forKey: "wavespeedApiKey"), !apiKey.isEmpty else {
            return ToolResult(text: "API key not configured")
        }
        
        let url = URL(string: "https://api.wavespeed.ai/api/v3/google/nano-banana/text-to-image")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        
        let body: [String: Any] = [
            "enable_base64_output": false,
            "enable_sync_mode": true,
            "output_format": "png",
            "prompt": prompt
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let dataObj = json["data"] as? [String: Any],
                  let outputs = dataObj["outputs"] as? [String] else {
                return ToolResult(text: "Failed to generate image")
            }
            
            // Fetch all images from outputs
            var imageDataArray: [Data] = []
            for imageUrl in outputs {
                guard let url = URL(string: imageUrl) else { continue }
                if let (imageData, _) = try? await URLSession.shared.data(from: url) {
                    imageDataArray.append(imageData)
                }
            }
            
            return ToolResult(text: "", data: imageDataArray)
        } catch {
            return ToolResult(text: "Network error")
        }
    }
}
