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
    private(set) var messages: [ChatMessage] = []
    private(set) var isLoading = false
    private(set) var error: String?
    
    var currentMessageText = ""
    var selectedImage: PhotosPickerItem?
    
    private var openAI: OpenAI?
    let settings: AppSettings
    
    init(settings: AppSettings) {
        self.settings = settings
        updateClient()
    }
    
    func updateClient() {
        guard !settings.apiKey.isEmpty else {
            openAI = nil
            return
        }
        
        let config = OpenAI.Configuration(
            token: settings.apiKey,
            host: settings.host,
            basePath: settings.basePath
        )
        openAI = OpenAI(configuration: config)
    }
    
    func sendMessage() async {
        guard openAI != nil else {
            error = "Please configure API settings"
            return
        }
        
        let content = currentMessageText.trimmingCharacters(in: .whitespacesAndNewlines)
        
        // Convert selectedImage to Data if present
        var imageData: Data?
        if let selectedImage = selectedImage {
            imageData = try? await selectedImage.loadTransferable(type: Data.self)
        }
        
        guard !content.isEmpty || imageData != nil else { return }
        
        let userMessage = ChatMessage(
            role: .user,
            content: content.isEmpty ? "What's in this image?" : content,
            imageData: imageData
        )
        messages.append(userMessage)
        
        // Clear the input state
        currentMessageText = ""
        selectedImage = nil
        
        await streamChatCompletion()
    }
    
    private func streamChatCompletion() async {
        guard let openAI else { return }
        
        isLoading = true
        error = nil
        
        do {
            let query = ChatQuery(
                messages: convertToAPIMessages(),
                model: .init(settings.model)
            )
            
            let stream: AsyncThrowingStream<ChatStreamResult, Error> = openAI.chatsStream(query: query)
            
            var currentMessageId: String?
            var accumulatedContent = ""
            
            for try await result in stream {
                guard let choice = result.choices.first else { continue }
                
                if currentMessageId == nil {
                    currentMessageId = result.id
                }
                
                // Handle content streaming
                if let contentDelta = choice.delta.content {
                    accumulatedContent += contentDelta
                    
                    if let index = messages.firstIndex(where: { $0.id == currentMessageId }) {
                        messages[index] = ChatMessage(
                            id: currentMessageId!,
                            role: .assistant,
                            content: accumulatedContent
                        )
                    } else {
                        messages.append(ChatMessage(
                            id: currentMessageId!,
                            role: .assistant,
                            content: accumulatedContent
                        ))
                    }
                }
            }
            
            isLoading = false
            
        } catch {
            self.error = error.localizedDescription
            isLoading = false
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
}
