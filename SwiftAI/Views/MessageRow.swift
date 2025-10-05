//
//  MessageRow.swift
//  SwiftAI
//
//  Created on 05/10/2025.
//

import SwiftUI
import OpenAI

struct MessageRow: View {
    let message: ChatMessage
    
    var body: some View {
        HStack(alignment: .top, spacing: 12) {
            if message.role == .user {
                Spacer()
            }
            
            VStack(alignment: message.role == .user ? .trailing : .leading, spacing: 8) {
                // Image if present
                if let imageData = message.imageData,
                   let uiImage = UIImage(data: imageData) {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFill()
                        .frame(maxWidth: 200, maxHeight: 200)
                        .cornerRadius(8)
                }
                
                // Message content
                if !message.content.isEmpty {
                    Text(message.content)
                        .padding(10)
                        .background(backgroundColor)
                        .foregroundColor(foregroundColor)
                        .cornerRadius(12)
                }
                
                // Tool calls display
                if !message.toolCalls.isEmpty {
                    ForEach(message.toolCalls) { toolCall in
                        ToolCallView(toolCall: toolCall, role: message.role)
                    }
                }
                
                // Timestamp
                Text(message.createdAt, style: .time)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
            
            if message.role != .user {
                Spacer()
            }
        }
        .padding(.horizontal)
    }
    
    private var backgroundColor: Color {
        switch message.role {
        case .user:
            return .blue
        case .tool:
            return Color(.systemGray6)
        default:
            return Color(.systemGray5)
        }
    }
    
    private var foregroundColor: Color {
        switch message.role {
        case .user:
            return .white
        default:
            return .primary
        }
    }
}
