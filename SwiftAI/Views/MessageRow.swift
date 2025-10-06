//
//  MessageRow.swift
//  SwiftAI
//
//  Created on 05/10/2025.
//

import SwiftUI
import OpenAI
import SwiftMediaViewer

struct MessageRow: View {
    let message: ChatMessage
    
    var body: some View {
        VStack(alignment: message.role == .user ? .trailing : .leading, spacing: 8) {
            // Images if present
            if !message.imageDatas.isEmpty {
                FlowLayout {
                    ForEach(Array(message.imageDatas.enumerated()), id: \.offset) { _, imageData in
                        SMVImageData(data: imageData)
                            .scaledToFill()
                            .frame(maxWidth: 150, maxHeight: 150)
                            .cornerRadius(8)
                    }
                }
            }
            
            // Message content
            if !message.content.isEmpty {
//                Group {
//                    if message.role == .user {
//                        Text(message.content)
//                            .background(.blue.gradient)
//                            .foregroundStyle(.white)
//                    } else if message.role == .assistant {
//                        Text(message.content)
//                            .background(.background.secondary)
//                    }
//                }
//                .padding(.horizontal, 14)
//                .padding(.vertical, 10)
//                .cornerRadius(24)
                Group {
                    if message.role == .user {
                        Text(message.content)
                            .padding(12)
                            .glassEffect(.regular.tint(.accentColor), in: .rect(cornerRadius: 24))
                            .foregroundStyle(.white)
                    } else if message.role == .assistant {
                        Text(message.content)
                            .padding(12)
                            .glassEffect(in: .rect(cornerRadius: 24))
                    }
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
