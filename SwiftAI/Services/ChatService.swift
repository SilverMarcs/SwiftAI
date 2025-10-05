//
//  OpenAIService.swift
//  SwiftAI
//
//  Created on 05/10/2025.
//

import Foundation
import PhotosUI
import SwiftUI
import OpenAI

@Observable
class ChatService {
    var messages: [ChatMessage] = []
    private(set) var isLoading = false
    
    var currentMessageText = ""
    var selectedImageData: Data?
    
    var expandColor = false
    var updateTrigger = 0 // Force UI updates
    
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
        
        // Use selectedImageData directly
        let imageData = selectedImageData
        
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
        selectedImageData = nil
        
        await streamChatCompletion(with: client)
        
        withAnimation {
            expandColor = false
        }
    }
    
    private func streamChatCompletion(with client: OpenAIClient) async {
        isLoading = true
        defer { isLoading = false }
        
        do {
            let requestMessages = messages.compactMap { $0.toAPIMessage() }
            
            // Add system message for concise responses
            let systemMessage = ChatRequestMessage(
                role: .system,
                content: [MessageContent(text: "keep your response very concise.")]
            )
            let messagesWithSystem = [systemMessage] + requestMessages
            
            // Include tools in the request
            let tools = ToolRegistry.allTools.map { $0.toAPITool() }
            let stream = client.streamChatCompletion(messages: messagesWithSystem, tools: tools)
            
            var accumulatedToolCalls = [Int: (id: String?, name: String?, arguments: String)]()
            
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
                
                // Handle tool calls streaming
                if let toolCallDeltas = choice.delta.tool_calls {
                    for toolCallDelta in toolCallDeltas {
                        let index = toolCallDelta.index ?? 0
                        
                        // Initialize or update the tool call at this index
                        if accumulatedToolCalls[index] == nil {
                            accumulatedToolCalls[index] = (
                                id: toolCallDelta.id,
                                name: toolCallDelta.function?.name,
                                arguments: ""
                            )
                        }
                        
                        // Update ID if provided
                        if let id = toolCallDelta.id {
                            accumulatedToolCalls[index]?.id = id
                        }
                        
                        // Update function name if provided
                        if let name = toolCallDelta.function?.name {
                            accumulatedToolCalls[index]?.name = name
                        }
                        
                        // Append arguments if provided
                        if let argumentsDelta = toolCallDelta.function?.arguments {
                            accumulatedToolCalls[index]?.arguments += argumentsDelta
                        }
                    }
                }
                
                // Handle finish reason - tool calls
                if let finishReason = choice.finish_reason, finishReason == "tool_calls" {
                    // Convert accumulated tool calls to ToolCall objects
                    let toolCalls = accumulatedToolCalls.values.compactMap { tc -> ToolCall? in
                        guard let id = tc.id, let name = tc.name else { return nil }
                        return ToolCall(id: id, name: name, arguments: tc.arguments)
                    }
                    
                    // Update the last assistant message with tool calls
                    if let lastIndex = messages.indices.last, messages[lastIndex].role == .assistant {
                        var msg = messages[lastIndex]
                        msg.toolCalls = toolCalls
                        messages[lastIndex] = msg
                    }
                    
                    // Execute tool calls and check if we need to continue
                    let needsFollowup = await executeToolCalls(toolCalls)
                    
                    // Only continue the conversation if tools require AI follow-up
                    if needsFollowup {
                        // Add a new empty assistant message for the follow-up response
                        let followupAssistantMessage = ChatMessage(role: .assistant, content: "")
                        messages.append(followupAssistantMessage)
                        
                        await streamChatCompletion(with: client)
                    }
                }
            }
        } catch {
            print("Error: \(error.localizedDescription)")
        }
    }
    
    private func executeToolCalls(_ toolCalls: [ToolCall]) async -> Bool {
        var needsFollowup = false
        
        for var toolCall in toolCalls {
            // Execute the tool with full message history
            let result = await ToolRegistry.executeTool(name: toolCall.name, arguments: toolCall.arguments, messages: messages)
            print("DEBUG: ChatService - Tool result: text='\(result.text)', dataSize=\(result.data?.count ?? 0)")
            toolCall.result = result.text
            toolCall.resultData = result.data
            
            // Check if this tool needs AI follow-up
            let requiresFollowup = ToolRegistry.requiresFollowup(toolName: toolCall.name)
            
            if requiresFollowup {
                needsFollowup = true
                
                // Only add tool message if AI needs to process the result
                let toolMessage = ChatMessage(
                    role: .tool,
                    content: toolCall.name,
                    toolCalls: [toolCall]
                )
                messages.append(toolMessage)
            } else {
                // For tools that don't need follow-up, just update the assistant message
                if let lastIndex = messages.indices.last, messages[lastIndex].role == .assistant {
                    var msg = messages[lastIndex]
                    var updatedToolCalls = msg.toolCalls
                    if let idx = updatedToolCalls.firstIndex(where: { $0.id == toolCall.id }) {
                        print("DEBUG: ChatService - Updating toolCall \(toolCall.id) with result: '\(toolCall.result ?? "nil")', dataSize: \(toolCall.resultData?.count ?? 0)")
                        updatedToolCalls[idx] = toolCall
                        let newMessage = ChatMessage(
                            role: msg.role,
                            content: msg.content,
                            imageData: msg.imageData,
                            toolCalls: updatedToolCalls,
                            createdAt: msg.createdAt
                        )
                        messages[lastIndex] = newMessage
                        updateTrigger += 1 // Force UI update
                        print("DEBUG: ChatService - Message replaced, toolCalls count: \(messages[lastIndex].toolCalls.count), updateTrigger: \(updateTrigger)")
                    } else {
                        print("DEBUG: ChatService - Could not find toolCall with id \(toolCall.id)")
                    }
                } else {
                    print("DEBUG: ChatService - No assistant message found to update")
                }
            }
        }
        
        return needsFollowup
    }
    
    func clearMessages() {
        messages.removeAll()
    }
}
