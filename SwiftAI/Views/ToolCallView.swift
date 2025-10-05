//
//  ToolCallView.swift
//  SwiftAI
//
//  Created by Zabir Raihan on 05/10/2025.
//

import SwiftUI

struct ToolCallView: View {
    let toolCall: ToolCall
    let role: MessageRole
    
    @State private var isExpanded = false
    
    var body: some View {
        VStack(alignment: .leading, spacing: 6) {
            // Tool header
            HStack {
                Image(systemName: "wrench.and.screwdriver.fill")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                Text(role == .tool ? "Tool Result: \(toolCall.name)" : "Calling: \(toolCall.name)")
                    .font(.caption)
                    .fontWeight(.semibold)
                
                Spacer()
                
                Button(action: { isExpanded.toggle() }) {
                    Image(systemName: isExpanded ? "chevron.up" : "chevron.down")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                }
            }
            
            // Tool result (for tool role messages)
            if role == .tool, let result = toolCall.result {
                VStack(alignment: .leading, spacing: 4) {
                    Text(result)
                        .font(.caption)
                        .padding(8)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.systemGreen).opacity(0.1))
                        .cornerRadius(6)
                    
                    // Show result data if present (e.g., for images or other binary data)
                    if let resultData = toolCall.resultData {
                        if let image = UIImage(data: resultData) {
                            Image(uiImage: image)
                                .resizable()
                                .scaledToFit()
                                .frame(maxWidth: 200, maxHeight: 200)
                                .cornerRadius(6)
                        } else {
                            Text("Binary data: \(resultData.count) bytes")
                                .font(.caption2)
                                .foregroundStyle(.secondary)
                        }
                    }
                }
            }
            
            // Expanded details
            if isExpanded {
                VStack(alignment: .leading, spacing: 4) {
                    Text("Arguments:")
                        .font(.caption2)
                        .foregroundStyle(.secondary)
                    
                    Text(formattedArguments)
                        .font(.system(.caption, design: .monospaced))
                        .padding(6)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(.systemGray6))
                        .cornerRadius(4)
                    
                    if let result = toolCall.result, role != .tool {
                        Text("Result:")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                        
                        Text(result)
                            .font(.caption)
                            .padding(6)
                            .frame(maxWidth: .infinity, alignment: .leading)
                            .background(Color(.systemGreen).opacity(0.1))
                            .cornerRadius(4)
                    }
                }
            }
        }
        .padding(10)
        .background(Color(.systemGray5).opacity(0.5))
        .cornerRadius(8)
    }
    
    private var formattedArguments: String {
        // Try to pretty-print JSON
        if let data = toolCall.arguments.data(using: .utf8),
           let json = try? JSONSerialization.jsonObject(with: data),
           let prettyData = try? JSONSerialization.data(withJSONObject: json, options: .prettyPrinted),
           let prettyString = String(data: prettyData, encoding: .utf8) {
            return prettyString
        }
        return toolCall.arguments
    }
}
