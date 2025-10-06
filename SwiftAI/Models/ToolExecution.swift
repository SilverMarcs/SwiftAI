//
//  ToolExecution.swift
//  SwiftAI
//
//  Created by Zabir Raihan on 06/10/2025.
//

import Foundation

extension Tool {
    internal func executeGenerateImage(arguments: String) async -> ToolCall.Result {
        guard let data = arguments.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let prompt = json["prompt"] as? String else {
            return ToolCall.Result(text: "Invalid prompt", data: [])
        }
        
        guard let apiKey = UserDefaults.standard.string(forKey: "wavespeedApiKey"), !apiKey.isEmpty else {
            return ToolCall.Result(text: "API key not configured", data: [])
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
                return ToolCall.Result(text: "Failed to generate image", data: [])
            }
            
            var imageDataArray: [Data] = []
            for imageUrl in outputs {
                guard let url = URL(string: imageUrl) else { continue }
                if let (imageData, _) = try? await URLSession.shared.data(from: url) {
                    imageDataArray.append(imageData)
                }
            }
            
            return ToolCall.Result(text: "", data: imageDataArray)
        } catch {
            return ToolCall.Result(text: "Network error", data: [])
        }
    }
    
    internal func executeEditImage(arguments: String, messages: [ChatMessage]) async -> ToolCall.Result {
        guard let data = arguments.data(using: .utf8),
              let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              let editPrompt = json["prompt"] as? String else {
            return ToolCall.Result(text: "Invalid prompt", data: [])
        }
        
        guard let apiKey = UserDefaults.standard.string(forKey: "wavespeedApiKey"), !apiKey.isEmpty else {
            return ToolCall.Result(text: "API key not configured", data: [])
        }
        
        // Collect all images from chat history
        var imageList: [String] = []
        for message in messages {
            for imageData in message.imageDatas {
                imageList.append(imageData.base64EncodedString())
            }
            for toolCall in message.toolCalls {
                if let result = toolCall.result {
                    for resultData in result.data {
                        imageList.append(resultData.base64EncodedString())
                    }
                }
            }
        }
        
        guard !imageList.isEmpty else {
            return ToolCall.Result(text: "No image found in chat history", data: [])
        }
        
        // Build context prompt from chat history
        var contextParts: [String] = []
        for message in messages {
            if message.role == .user && !message.content.isEmpty {
                contextParts.append("User: \(message.content)")
            } else if message.role == .assistant && !message.content.isEmpty {
                contextParts.append("Assistant: \(message.content)")
            }
        }
        
        let contextPrompt = contextParts.joined(separator: "\n")
        let fullPrompt = contextPrompt.isEmpty ? editPrompt : "\(contextPrompt)\n\nEdit instruction: \(editPrompt)"
        
        let url = URL(string: "https://api.wavespeed.ai/api/v3/google/nano-banana/edit")!
        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
        
        let body: [String: Any] = [
            "enable_base64_output": false,
            "enable_sync_mode": true,
            "images": imageList,
            "output_format": "png",
            "prompt": fullPrompt
        ]
        request.httpBody = try? JSONSerialization.data(withJSONObject: body)
        
        do {
            let (data, _) = try await URLSession.shared.data(for: request)
            guard let json = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
                  let dataObj = json["data"] as? [String: Any],
                  let outputs = dataObj["outputs"] as? [String] else {
                return ToolCall.Result(text: "Failed to edit image", data: [])
            }
            
            var imageDataArray: [Data] = []
            for imageUrl in outputs {
                guard let url = URL(string: imageUrl) else { continue }
                if let (imageData, _) = try? await URLSession.shared.data(from: url) {
                    imageDataArray.append(imageData)
                }
            }
            
            return ToolCall.Result(text: "", data: imageDataArray)
        } catch {
            return ToolCall.Result(text: "Network error", data: [])
        }
    }
}
