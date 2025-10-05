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
    let description = "Generates an image from a text prompt using AI. Creates new images based on detailed descriptions."
    let parameters: [String: Any] = [
        "type": "object",
        "properties": [
            "prompt": [
                "type": "string",
                "description": "A detailed description of the image to generate. Be specific about subjects, style, lighting, composition, and atmosphere."
            ]
        ],
        "required": ["prompt"]
    ]
    
    // This tool generates images that should be shown to the user without AI commentary
    let requiresAIFollowup: Bool = false
    
    func executeTool(arguments: String, messages: [ChatMessage]) async -> ToolResult {
        // Parse arguments
        guard let data = arguments.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let prompt = json["prompt"] as? String else {
            return ToolResult(text: "Error: Invalid arguments - prompt required")
        }
        
        // Get API key from settings
        guard let apiKey = UserDefaults.standard.string(forKey: "wavespeedApiKey"),
              !apiKey.isEmpty else {
            return ToolResult(text: "Error: Wavespeed API key not configured. Please add it in Settings.")
        }
        
        // Submit the task
        let url = URL(string: "https://api.wavespeed.ai/api/v3/google/nano-banana/text-to-image")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        
        let requestBody: [String: Any] = [
            "enable_base64_output": false,
            "enable_sync_mode": false,
            "output_format": "png",
            "prompt": prompt
        ]
        
        guard let jsonData = try? JSONSerialization.data(withJSONObject: requestBody) else {
            return ToolResult(text: "Error: Failed to create request")
        }
        
        request.httpBody = jsonData
        
        // Submit task and get request ID
        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            
            // Parse response to get request ID
            guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let dataObj = json["data"] as? [String: Any],
                  let requestId = dataObj["id"] as? String else {
                if let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                   let errorMessage = json["error"] as? String {
                    return ToolResult(text: "Error: \(errorMessage)")
                } else {
                    return ToolResult(text: "Error: Failed to parse response")
                }
            }
            
            // Poll for result
            return await pollForResult(requestId: requestId, apiKey: apiKey, taskDescription: "Generated image for: \(prompt)")
        } catch {
            return ToolResult(text: "Error: Network request failed - \(error.localizedDescription)")
        }
    }
    
    private func pollForResult(requestId: String, apiKey: String, taskDescription: String) async -> ToolResult {
        let maxAttempts = 60 // 60 seconds max
        let pollInterval: UInt64 = 1_000_000_000 // 1 second in nanoseconds
        
        for _ in 0..<maxAttempts {
            let url = URL(string: "https://api.wavespeed.ai/api/v3/predictions/\(requestId)/result")!
            var request = URLRequest(url: url)
            request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
            
            do {
                let (data, _) = try await URLSession.shared.data(for: request)
                
                guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                      let dataObj = json["data"] as? [String: Any],
                      let status = dataObj["status"] as? String else {
                    return ToolResult(text: "Error: Invalid polling response")
                }
                
                if status == "completed" {
                    if let outputs = dataObj["outputs"] as? [String],
                       let imageUrl = outputs.first {
                        // Download the image
                        if let url = URL(string: imageUrl),
                           let imageData = try? Data(contentsOf: url) {
                            return ToolResult(text: taskDescription, data: imageData)
                        } else {
                            return ToolResult(text: "Error: Failed to download image from URL")
                        }
                    } else {
                        return ToolResult(text: "Error: No output URL in response")
                    }
                } else if status == "failed" {
                    let errorMsg = dataObj["error"] as? String ?? "Unknown error"
                    return ToolResult(text: "Error: Task failed - \(errorMsg)")
                } else {
                    // Still processing, wait and continue polling
                    try? await Task.sleep(nanoseconds: pollInterval)
                }
            } catch {
                return ToolResult(text: "Error: Polling failed - \(error.localizedDescription)")
            }
        }
        
        return ToolResult(text: "Error: Image generation timed out")
    }
}
