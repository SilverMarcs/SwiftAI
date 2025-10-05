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
                        .frame(maxWidth: 150, maxHeight: 150)
                        .cornerRadius(8)
                }
                
                // Message content
                if !message.content.isEmpty {
                    if message.role == .user {
                        Text(message.content)
                            .padding(10)
                            .background(.blue.gradient)
                            .foregroundStyle(.white)
                            .cornerRadius(14)
                    } else if message.role == .assistant {
                        Text(message.content)
                    }
                }
                
                // Tool calls display
                if !message.toolCalls.isEmpty {
                    ForEach(message.toolCalls, id: \.self) { toolCall in
                        ToolCallView(toolCall: toolCall)
                    }
                }
            }
            
            if message.role != .user {
                Spacer()
            }
        }
    }
}
