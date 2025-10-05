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
    let description = "Edits or modifies an existing image based on a text prompt. Use this when the user wants to modify, adjust, or iterate on an image that was previously shared or generated. The tool has access to the full conversation history including all images."
    let parameters: [String: Any] = [
        "type": "object",
        "properties": [
            "prompt": [
                "type": "string",
                "description": "A detailed description of how to edit or modify the image. Be specific about what changes to make (e.g., 'change background to sunset', 'make colors more vibrant', 'add a rainbow in the sky')."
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
        
        // Collect all images from message history (from both user messages and tool results)
        var imageBase64Strings: [String] = []
        
        for message in messages {
            // Check user-uploaded images
            if let imageData = message.imageData,
               let base64 = imageData.base64EncodedString().addingPercentEncoding(withAllowedCharacters: .alphanumerics) {
                let base64String = imageData.base64EncodedString()
                if base64String.count < 30_000_000 { // 30MB limit
                    imageBase64Strings.append(base64String)
                }
            }
            
            // Check tool result images (e.g., from generate_image or previous edit_image calls)
            for toolCall in message.toolCalls {
                if let resultData = toolCall.resultData {
                    let base64String = resultData.base64EncodedString()
                    if base64String.count < 30_000_000 { // 30MB limit
                        imageBase64Strings.append(base64String)
                    }
                }
            }
        }
        
        guard !imageBase64Strings.isEmpty else {
            return ToolResult(text: "Error: No images found in conversation history to edit")
        }
        
        // Use the most recent image for editing
        let imageToEdit = imageBase64Strings.last!
        
        // Submit the edit task
        let url = URL(string: "https://api.wavespeed.ai/api/v3/google/nano-banana/edit")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        
        let requestBody: [String: Any] = [
            "enable_base64_output": false,
            "enable_sync_mode": false,
            "images": [imageToEdit],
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
            return await pollForResult(requestId: requestId, apiKey: apiKey, taskDescription: "Edited image: \(prompt)")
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
                        print("DEBUG: Edit Image URL received: \(imageUrl)")
                        // Download the image asynchronously
                        if let url = URL(string: imageUrl) {
                            do {
                                print("DEBUG: Starting edit image download from: \(url)")
                                let (imageData, response) = try await URLSession.shared.data(from: url)
                                print("DEBUG: Edit image download completed. Size: \(imageData.count) bytes")
                                if let httpResponse = response as? HTTPURLResponse {
                                    print("DEBUG: Edit HTTP status: \(httpResponse.statusCode)")
                                }
                                return ToolResult(text: taskDescription, data: imageData)
                            } catch {
                                print("DEBUG: Edit image download failed: \(error)")
                                return ToolResult(text: "Error: Failed to download image from URL - \(error.localizedDescription)")
                            }
                        } else {
                            print("DEBUG: Invalid edit image URL: \(imageUrl)")
                            return ToolResult(text: "Error: Invalid image URL")
                        }
                    } else {
                        print("DEBUG: No outputs in edit response")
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
        
        return ToolResult(text: "Error: Image editing timed out")
    }
}

