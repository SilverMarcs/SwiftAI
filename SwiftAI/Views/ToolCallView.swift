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
        Group {
            // Use tool-specific view if available
            switch toolCall.name {
            case "generate_color_swatch":
                colorSwatchView
            case "get_current_time":
                timeToolView
            case "calculator":
                calculatorView
            case "generate_image":
                imageGenerateView
            case "edit_image":
                imageEditView
            default:
                defaultView
            }
        }
        .onAppear {
            print("DEBUG: ToolCallView appeared for tool '\(toolCall.name)', id: \(toolCall.id), result: '\(toolCall.result ?? "nil")', dataSize: \(toolCall.resultData?.count ?? 0)")
        }
        .onChange(of: toolCall.result) { oldValue, newValue in
            print("DEBUG: ToolCallView result changed from '\(oldValue ?? "nil")' to '\(newValue ?? "nil")'")
        }
        .onChange(of: toolCall.resultData) { oldValue, newValue in
            print("DEBUG: ToolCallView resultData changed from \(oldValue?.count ?? 0) to \(newValue?.count ?? 0) bytes")
        }
    }    // Color swatch specific view
    private var colorSwatchView: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "paintpalette.fill")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                Text("Color Swatch")
                    .font(.caption)
                    .fontWeight(.semibold)
                
                Spacer()
            }
            
            if let resultData = toolCall.resultData, let image = UIImage(data: resultData) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxWidth: 200, maxHeight: 100)
                    .cornerRadius(8)
            }
            
            if let result = toolCall.result {
                Text(result)
                    .font(.caption2)
                    .foregroundStyle(.secondary)
            }
        }
        .padding(10)
        .background(Color(.systemGray5).opacity(0.5))
        .cornerRadius(8)
    }
    
    // Time tool specific view
    private var timeToolView: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "clock.fill")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                Text(role == .tool ? "Time Result" : "Getting Time")
                    .font(.caption)
                    .fontWeight(.semibold)
                
                Spacer()
            }
            
            if let result = toolCall.result {
                Text(result)
                    .font(.caption)
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.systemBlue).opacity(0.1))
                    .cornerRadius(6)
            }
        }
        .padding(10)
        .background(Color(.systemGray5).opacity(0.5))
        .cornerRadius(8)
    }
    
    // Calculator specific view
    private var calculatorView: some View {
        VStack(alignment: .leading, spacing: 6) {
            HStack {
                Image(systemName: "function")
                    .font(.caption)
                    .foregroundStyle(.secondary)
                
                Text("Calculator")
                    .font(.caption)
                    .fontWeight(.semibold)
                
                Spacer()
            }
            
            if let result = toolCall.result {
                Text("Result: \(result)")
                    .font(.caption)
                    .fontWeight(.medium)
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.systemGreen).opacity(0.1))
                    .cornerRadius(6)
            }
        }
        .padding(10)
        .background(Color(.systemGray5).opacity(0.5))
        .cornerRadius(8)
    }
    
    // Image generation specific view
    private var imageGenerateView: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "photo.badge.plus.fill")
                    .font(.caption)
                    .foregroundStyle(.purple)
                
                Text("Generated Image")
                    .font(.caption)
                    .fontWeight(.semibold)
                
                Spacer()
            }
            
            if let resultData = toolCall.resultData {
                Text("DEBUG: ToolCallView - resultData exists, size: \(resultData.count)")
                if resultData.count > 8 {
                    let header = resultData.prefix(8).map { String(format: "%02x", $0) }.joined(separator: " ")
                    Text("DEBUG: ToolCallView - Data header: \(header)")
                }
                if let image = UIImage(data: resultData) {
                    Text("DEBUG: ToolCallView - UIImage created successfully, size: \(image.size)")
                    VStack(spacing: 4) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: 300, maxHeight: 300)
                            .cornerRadius(12)
                            .background(Color.gray.opacity(0.1))
                        
                        Text("Image: \(Int(image.size.width))×\(Int(image.size.height)) • \(resultData.count) bytes")
                            .font(.caption2)
                            .foregroundStyle(.secondary)
                    }
                } else {
                    Text("DEBUG: ToolCallView - Failed to create UIImage from data")
                    Text("Failed to create image from data (\(resultData.count) bytes)")
                        .font(.caption)
                        .foregroundStyle(.red)
                }
            } else if toolCall.result?.starts(with: "Error:") == true {
                Text(toolCall.result ?? "")
                    .font(.caption)
                    .foregroundStyle(.red)
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.systemRed).opacity(0.1))
                    .cornerRadius(6)
            } else if let result = toolCall.result {
                // Show result text if no image data but we have a result
                Text(result)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.systemGray).opacity(0.1))
                    .cornerRadius(6)
                
                if let resultData = toolCall.resultData {
                    Text("Image data present but invalid: \(resultData.count) bytes")
                        .font(.caption2)
                        .foregroundStyle(.orange)
                } else {
                    Text("No image data received")
                        .font(.caption2)
                        .foregroundStyle(.orange)
                }
            } else {
                Text("No result or data available")
                    .font(.caption)
                    .foregroundStyle(.gray)
            }
        }
        .padding(10)
        .background(Color(.systemGray5).opacity(0.5))
        .cornerRadius(8)
    }
    
    // Image edit specific view
    private var imageEditView: some View {
        VStack(alignment: .leading, spacing: 8) {
            HStack {
                Image(systemName: "photo.badge.arrow.down.fill")
                    .font(.caption)
                    .foregroundStyle(.blue)
                
                Text("Edited Image")
                    .font(.caption)
                    .fontWeight(.semibold)
                
                Spacer()
            }
            
            if let resultData = toolCall.resultData, let image = UIImage(data: resultData) {
                Image(uiImage: image)
                    .resizable()
                    .scaledToFit()
                    .frame(maxHeight: 400)
                    .cornerRadius(12)
            } else if toolCall.result?.starts(with: "Error:") == true {
                Text(toolCall.result ?? "")
                    .font(.caption)
                    .foregroundStyle(.red)
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.systemRed).opacity(0.1))
                    .cornerRadius(6)
            } else if let result = toolCall.result {
                // Show result text if no image data but we have a result
                Text(result)
                    .font(.caption)
                    .foregroundStyle(.secondary)
                    .padding(8)
                    .frame(maxWidth: .infinity, alignment: .leading)
                    .background(Color(.systemGray).opacity(0.1))
                    .cornerRadius(6)
                
                if let resultData = toolCall.resultData {
                    Text("Image data present but invalid: \(resultData.count) bytes")
                        .font(.caption2)
                        .foregroundStyle(.orange)
                } else {
                    Text("No image data received")
                        .font(.caption2)
                        .foregroundStyle(.orange)
                }
            }
        }
        .padding(10)
        .background(Color(.systemGray5).opacity(0.5))
        .cornerRadius(8)
    }
    
    // Default fallback view
    private var defaultView: some View {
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
}

// Separate view for default tool display
private extension ToolCallView {
    var formattedArguments: String {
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
