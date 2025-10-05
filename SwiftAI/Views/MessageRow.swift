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
        VStack(alignment: message.role == .user ? .trailing : .leading, spacing: 8) {
            // Images if present
            if !message.imageDatas.isEmpty {
                FlowLayout {
                    ForEach(Array(message.imageDatas.enumerated()), id: \.offset) { _, imageData in
                        if let uiImage = UIImage(data: imageData) {
                            Image(uiImage: uiImage)
                                .resizable()
                                .scaledToFill()
                                .frame(maxWidth: 150, maxHeight: 150)
                                .cornerRadius(8)
                        }
                    }
                }
            }
            
            
            // Message content
            if !message.content.isEmpty {
                if message.role == .user {
                    Text(message.content)
                        .padding(10)
                        .background(.blue.gradient, in: .rect(cornerRadius: 14))
                        .foregroundStyle(.white)
                } else if message.role == .assistant {
                    Text(message.content)
                        .padding(10)
                        .background(.background.secondary, in: .rect(cornerRadius: 14))
                }
            }
            
            // Tool calls display
            if !message.toolCalls.isEmpty {
                ForEach(message.toolCalls, id: \.self) { toolCall in
                    ToolCallView(toolCall: toolCall)
                }
            }
        }
        .padding(message.role == .user ? .leading : .trailing, 60)
        .frame(maxWidth: .infinity, alignment: message.role == .user ? .trailing : .leading)
    }
}
