//
//  OpenAIClient.swift
//  SwiftAI
//
//  Created on 05/10/2025.
//

import Foundation

// MARK: - Message Types

enum MessageRole: String, Codable {
    case system
    case user
    case assistant
    case developer
    case tool
}

struct MessageContent: Codable {
    var type: String
    var text: String?
    var imageUrl: ImageURL?
    
    enum CodingKeys: String, CodingKey {
        case type
        case text
        case imageUrl = "image_url"
    }
    
    struct ImageURL: Codable {
        let url: String
        let detail: String?
    }
}

struct ChatRequestMessage: Codable {
    let role: String
    let content: Content
    
    enum Content: Codable {
        case string(String)
        case parts([MessageContent])
        
        init(from decoder: Decoder) throws {
            let container = try decoder.singleValueContainer()
            if let string = try? container.decode(String.self) {
                self = .string(string)
            } else if let parts = try? container.decode([MessageContent].self) {
                self = .parts(parts)
            } else {
                throw DecodingError.dataCorruptedError(
                    in: container,
                    debugDescription: "Content must be either a string or an array of parts"
                )
            }
        }
        
        func encode(to encoder: Encoder) throws {
            var container = encoder.singleValueContainer()
            switch self {
            case .string(let string):
                try container.encode(string)
            case .parts(let parts):
                try container.encode(parts)
            }
        }
    }
}

// MARK: - Request/Response Types

struct ChatCompletionRequest: Codable {
    let model: String
    let messages: [ChatRequestMessage]
    let stream: Bool
    let temperature: Double?
    let maxTokens: Int?
    let tools: [Tool]?
    
    enum CodingKeys: String, CodingKey {
        case model
        case messages
        case stream
        case temperature
        case maxTokens = "max_tokens"
        case tools
    }
    
    struct Tool: Codable {
        let type: String
        let function: Function
        
        struct Function: Codable {
            let name: String
            let description: String?
            let parameters: [String: AnyCodable]?
        }
    }
}

struct AnyCodable: Codable {
    let value: Any
    
    init(_ value: Any) {
        self.value = value
    }
    
    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        
        if let bool = try? container.decode(Bool.self) {
            value = bool
        } else if let int = try? container.decode(Int.self) {
            value = int
        } else if let double = try? container.decode(Double.self) {
            value = double
        } else if let string = try? container.decode(String.self) {
            value = string
        } else if let array = try? container.decode([AnyCodable].self) {
            value = array.map { $0.value }
        } else if let dictionary = try? container.decode([String: AnyCodable].self) {
            value = dictionary.mapValues { $0.value }
        } else {
            value = NSNull()
        }
    }
    
    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        
        switch value {
        case let bool as Bool:
            try container.encode(bool)
        case let int as Int:
            try container.encode(int)
        case let double as Double:
            try container.encode(double)
        case let string as String:
            try container.encode(string)
        case let array as [Any]:
            try container.encode(array.map { AnyCodable($0) })
        case let dictionary as [String: Any]:
            try container.encode(dictionary.mapValues { AnyCodable($0) })
        default:
            try container.encodeNil()
        }
    }
}

struct ChatStreamResponse: Codable {
    let id: String?
    let object: String?
    let created: Int?
    let model: String?
    let choices: [StreamChoice]
    
    struct StreamChoice: Codable {
        let index: Int
        let delta: Delta
        let finishReason: String?
        
        enum CodingKeys: String, CodingKey {
            case index
            case delta
            case finishReason = "finish_reason"
        }
    }
    
    struct Delta: Codable {
        let role: String?
        let content: String?
        let toolCalls: [ToolCall]?
        
        enum CodingKeys: String, CodingKey {
            case role
            case content
            case toolCalls = "tool_calls"
        }
    }
    
    struct ToolCall: Codable {
        let index: Int?
        let id: String?
        let type: String?
        let function: FunctionCall?
        
        struct FunctionCall: Codable {
            let name: String?
            let arguments: String?
        }
    }
}

// MARK: - OpenAI Client

class OpenAIClient {
    let apiKey: String
    let baseURL: String
    let model: String
    
    init(apiKey: String, baseURL: String = "https://api.openai.com/v1", model: String = "gpt-4o") {
        self.apiKey = apiKey
        self.baseURL = baseURL.hasSuffix("/") ? String(baseURL.dropLast()) : baseURL
        self.model = model
    }
    
    func streamChatCompletion(
        messages: [ChatRequestMessage],
        temperature: Double? = nil,
        maxTokens: Int? = nil,
        tools: [ChatCompletionRequest.Tool]? = nil
    ) -> AsyncThrowingStream<ChatStreamResponse, Error> {
        AsyncThrowingStream { continuation in
            Task {
                do {
                    let request = ChatCompletionRequest(
                        model: model,
                        messages: messages,
                        stream: true,
                        temperature: temperature,
                        maxTokens: maxTokens,
                        tools: tools
                    )
                    
                    let url = URL(string: "\(baseURL)/chat/completions")!
                    var urlRequest = URLRequest(url: url)
                    urlRequest.httpMethod = "POST"
                    urlRequest.setValue("application/json", forHTTPHeaderField: "Content-Type")
                    urlRequest.setValue("Bearer \(apiKey)", forHTTPHeaderField: "Authorization")
                    urlRequest.httpBody = try JSONEncoder().encode(request)
                    
                    let (asyncBytes, response) = try await URLSession.shared.bytes(for: urlRequest)
                    
                    guard let httpResponse = response as? HTTPURLResponse else {
                        throw OpenAIError.invalidResponse
                    }
                    
                    guard (200...299).contains(httpResponse.statusCode) else {
                        throw OpenAIError.httpError(statusCode: httpResponse.statusCode)
                    }
                    
                    var buffer = ""
                    
                    for try await byte in asyncBytes {
                        let char = Character(UnicodeScalar(byte))
                        buffer.append(char)
                        
                        // SSE format: data: {...}\n\n
                        if buffer.hasSuffix("\n\n") || buffer.hasSuffix("\r\n\r\n") {
                            let lines = buffer.components(separatedBy: .newlines)
                            
                            for line in lines {
                                let trimmed = line.trimmingCharacters(in: .whitespaces)
                                
                                if trimmed.hasPrefix("data: ") {
                                    let data = trimmed.dropFirst(6)
                                    
                                    if data == "[DONE]" {
                                        continuation.finish()
                                        return
                                    }
                                    
                                    if let jsonData = data.data(using: .utf8) {
                                        do {
                                            let streamResponse = try JSONDecoder().decode(ChatStreamResponse.self, from: jsonData)
                                            continuation.yield(streamResponse)
                                        } catch {
                                            // Skip malformed chunks
                                            continue
                                        }
                                    }
                                }
                            }
                            
                            buffer = ""
                        }
                    }
                    
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
        }
    }
    
    // Helper to convert image data to base64 data URL
    static func imageDataURL(from data: Data, mimeType: String = "image/jpeg") -> String {
        let base64 = data.base64EncodedString()
        return "data:\(mimeType);base64,\(base64)"
    }
}

// MARK: - Errors

enum OpenAIError: LocalizedError {
    case invalidResponse
    case httpError(statusCode: Int)
    case decodingError(Error)
    
    var errorDescription: String? {
        switch self {
        case .invalidResponse:
            return "Invalid response from server"
        case .httpError(let statusCode):
            return "HTTP error: \(statusCode)"
        case .decodingError(let error):
            return "Decoding error: \(error.localizedDescription)"
        }
    }
}
