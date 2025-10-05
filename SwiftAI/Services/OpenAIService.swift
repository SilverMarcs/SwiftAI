//
//  OpenAIService.swift
//  SwiftAI
//
//  Created on 05/10/2025.
//

import Foundation
import OpenAI
import PhotosUI
import SwiftUI

@Observable
class OpenAIService {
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
        let baseURL = UserDefaults.standard.string(forKey: "baseURL") ?? "api.openai.com"
        let model = UserDefaults.standard.string(forKey: "model") ?? "gpt-4o"
        
        let (host, basePath) = parseBaseURL(baseURL)
        
        let config = OpenAI.Configuration(
            token: apiKey,
            host: host,
            basePath: basePath
        )
        let openAI = OpenAI(configuration: config)
        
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
        
        await streamChatCompletion(with: openAI, model: model)
        
        withAnimation {
            expandColor = false
        }
    }
    
    private func streamChatCompletion(with openAI: OpenAI, model: String) async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            let query = ChatQuery(
                messages: convertToAPIMessages(),
                model: .init(model)
            )
            
            let stream: AsyncThrowingStream<ChatStreamResult, Error> = openAI.chatsStream(query: query)
            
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
            }
        } catch {
            print(error.localizedDescription)
        }
    }
    
    private func convertToAPIMessages() -> [ChatQuery.ChatCompletionMessageParam] {
        messages.compactMap { message in
            switch message.role {
            case .system:
                return .system(.init(content: .textContent(message.content)))
                
            case .developer:
                return .developer(.init(content: .textContent(message.content)))
                
            case .user:
                if let imageData = message.imageData {
                    return .user(.init(content: .contentParts([
                        .text(.init(text: message.content)),
                        .image(.init(imageUrl: .init(imageData: imageData, detail: nil)))
                    ])))
                } else {
                    return .user(.init(content: .string(message.content)))
                }
                
            case .assistant:
                return .assistant(.init(content: .textContent(message.content)))
                
            case .tool:
                return nil
            }
        }
    }
    
    func clearMessages() {
        messages.removeAll()
    }
    
    private func parseBaseURL(_ url: String) -> (host: String, basePath: String) {
        // Handle different URL formats
        let trimmedURL = url.trimmingCharacters(in: .whitespacesAndNewlines)
        
        var host = "api.openai.com"
        var basePath = "/v1"
        
        if trimmedURL.contains("://") {
            // Full URL like https://openrouter.ai/api
            if let urlComponents = URLComponents(string: trimmedURL) {
                host = urlComponents.host ?? "api.openai.com"
                basePath = urlComponents.path.isEmpty ? "/v1" : urlComponents.path
            }
        } else if trimmedURL.contains("/") {
            // Host with path like openrouter.ai/api
            let components = trimmedURL.split(separator: "/", maxSplits: 1, omittingEmptySubsequences: true)
            if components.count >= 2 {
                host = String(components[0])
                basePath = "/" + components[1...].joined(separator: "/")
            } else {
                host = trimmedURL
                basePath = "/v1"
            }
        } else {
            // Just host like api.openai.com
            host = trimmedURL
            basePath = "/v1"
        }
        
        // Ensure basePath starts with /
        if !basePath.hasPrefix("/") {
            basePath = "/" + basePath
        }
        
        return (host, basePath)
    }
}
