//
//  ImageEditTool.swift
//  SwiftAI
//
//  Created on 05/10/2025.
//

import Foundation
import UIKit

struct ImageEditTool: Tool {
    let name = "edit_image"
    let description = "Edits an existing image based on a text prompt."
    let parameters: [String: Any] = [
        "type": "object",
        "properties": [
            "prompt": ["type": "string", "description": "Description of how to edit the image"]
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
        
        // Get latest image from history
        var latestImage: String?
        for message in messages.reversed() {
            if let imageData = message.imageData {
                latestImage = imageData.base64EncodedString()
                break
            }
            for toolCall in message.toolCalls {
                if let resultData = toolCall.resultData {
                    latestImage = resultData.base64EncodedString()
                    break
                }
            }
            if latestImage != nil { break }
        }
        
        guard let imageToEdit = latestImage else {
            return ToolResult(text: "No image found")
        }
        
        let url = URL(string: "https://api.wavespeed.ai/api/v3/google/nano-banana/edit")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        
        let body: [String: Any] = [
            "enable_base64_output": false,
            "enable_sync_mode": false,
            "images": [imageToEdit],
            "output_format": "png",
            "prompt": prompt
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let dataObj = json["data"] as? [String: Any],
                  let requestId = dataObj["id"] as? String else {
                return ToolResult(text: "Failed to start edit")
            }
            
            return await pollForResult(requestId: requestId, apiKey: apiKey)
        } catch {
            return ToolResult(text: "Network error")
        }
    }
    
    private func pollForResult(requestId: String, apiKey: String) async -> ToolResult {
        for _ in 0..<60 {
            let url = URL(string: "https://api.wavespeed.ai/api/v3/predictions/\(requestId)/result")!
            var request = URLRequest(url: url)
            request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
            
            do {
                let (data, _) = try await URLSession.shared.data(for: request)
                guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                      let dataObj = json["data"] as? [String: Any],
                      let status = dataObj["status"] as? String else {
                    return ToolResult(text: "Invalid response")
                }
                
                if status == "completed" {
                    guard let outputs = dataObj["outputs"] as? [String],
                          let imageUrl = outputs.first,
                          let url = URL(string: imageUrl) else {
                        return ToolResult(text: "No image URL")
                    }
                    
                    let (imageData, _) = try await URLSession.shared.data(from: url)
                    return ToolResult(text: "", data: imageData)
                    
                } else if status == "failed" {
                    return ToolResult(text: "Edit failed")
                }
                
                try? await Task.sleep(nanoseconds: 1_000_000_000)
            } catch {
                return ToolResult(text: "Poll error")
            }
        }
        
        return ToolResult(text: "Timeout")
    }
}

