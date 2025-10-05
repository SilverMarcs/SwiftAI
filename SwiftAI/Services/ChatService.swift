//
//  OpenAIService.swift
//  SwiftAI
//
//  Created on 05/10/2025.
//

import Foundation
import PhotosUI
import SwiftUI

@Observable
class ChatService {
    var messages: [ChatMessage] = []
    private(set) var isLoading = false
    
    var currentMessageText = ""
    var selectedImage: PhotosPickerItem?
    
    var expandColor = false
    
    func sendMessage(proxy: ScrollViewProxy) async {
        expandColor = true
        
        DispatchQueue.main.async {
            withAnimation {
                proxy.scrollTo("bottom", anchor: .bottom)
            }
        }
        
        let apiKey = UserDefaults.standard.string(forKey: "apiKey") ?? ""
        let baseURL = UserDefaults.standard.string(forKey: "baseURL") ?? "https://api.openai.com/v1"
        let model = UserDefaults.standard.string(forKey: "model") ?? "gpt-4o"
        
        let client = OpenAIClient(apiKey: apiKey, baseURL: baseURL, model: model)
        
        let content = currentMessageText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Convert selectedImage to Data if present
        var imageData: Data?
        if let selectedImage = selectedImage {
            imageData = try? await selectedImage.loadTransferable(type: Data.self)
        }
        
        guard !content.isEmpty || imageData != nil else { 
            expandColor = false
            return 
        }
        
        let userMessage = ChatMessage(
            role: .user,
            content: content.isEmpty ? "What's in this image?" : content,
            imageData: imageData
        )
        messages.append(userMessage)
        
        // Immediately add an empty assistant message
        let assistantMessage = ChatMessage(role: .assistant, content: "")
        messages.append(assistantMessage)
        
        DispatchQueue.main.async {
            withAnimation {
                proxy.scrollTo("bottom", anchor: .bottom)
            }
        }
        
        // Clear the input state
        currentMessageText = ""
        selectedImage = nil
        
        await streamChatCompletion(with: client)
        
        withAnimation {
            expandColor = false
        }
    }
    
    private func streamChatCompletion(with client: OpenAIClient) async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            let requestMessages = convertToAPIMessages()
            let stream = client.streamChatCompletion(messages: requestMessages)
            
            for try await result in stream {
                guard let choice = result.choices.first else { continue }
                
                // Handle content streaming
                if let contentDelta = choice.delta.content {
                    if let lastIndex = messages.indices.last, messages[lastIndex].role == .assistant {
                        var msg = messages[lastIndex]
                        msg.appendContent(contentDelta)
                        messages[lastIndex] = msg
                    }
                }
                
                // Handle tool calls if needed (can be extended later)
                if let toolCalls = choice.delta.toolCalls {
                    // Tool calling support can be added here
                    print("Tool calls received: \(toolCalls)")
                }
            }
        } catch {
            print("Error: \(error.localizedDescription)")
        }
    }
    
    private func convertToAPIMessages() -> [ChatRequestMessage] {
        messages.compactMap { message in
            switch message.role {
            case .system:
                return ChatRequestMessage(
                    role: message.role,
                    content: [MessageContent(type: "text", text: message.content, imageUrl: nil)]
                )
                
            case .developer:
                return ChatRequestMessage(
                    role: message.role,
                    content: [MessageContent(type: "text", text: message.content, imageUrl: nil)]
                )
                
            case .user:
                if let imageData = message.imageData {
                    let imageURL = OpenAIClient.imageDataURL(from: imageData)
                    let parts: [MessageContent] = [
                        MessageContent(type: "text", text: message.content, imageUrl: nil),
                        MessageContent(
                            type: "image_url",
                            text: nil,
                            imageUrl: MessageContent.ImageURL(url: imageURL, detail: "auto")
                        )
                    ]
                    return ChatRequestMessage(role: message.role, content: parts)
                } else {
                    return ChatRequestMessage(role: message.role, content: [MessageContent(type: "text", text: message.content, imageUrl: nil)])
                }
                
            case .assistant:
                return ChatRequestMessage(
                    role: message.role,
                    content: [MessageContent(type: "text", text: message.content, imageUrl: nil)]
                )
                
            case .tool:
                return nil
            }
        }
    }
    
    func clearMessages() {
        messages.removeAll()
    }
}
