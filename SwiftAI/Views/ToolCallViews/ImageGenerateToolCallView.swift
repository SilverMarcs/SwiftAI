//
//  ImageGenerateToolCallView.swift
//  SwiftAI
//
//  Created on 06/10/2025.
//

import SwiftUI

struct ImageGenerateToolCallView: View {
    let toolCall: ToolCall
    
    var body: some View {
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
            
            if !toolCall.resultData.isEmpty {
                ForEach(Array(toolCall.resultData.enumerated()), id: \.offset) { index, imageData in
                    if let image = UIImage(data: imageData) {
                        Image(uiImage: image)
                            .resizable()
                            .scaledToFit()
                            .frame(maxWidth: 300, maxHeight: 300)
                            .cornerRadius(12)
                    }
                }
            } else if let result = toolCall.result, !result.isEmpty {
                Text(result)
                    .font(.caption)
                    .foregroundStyle(.red)
            }
        }
        .padding(10)
        .background(Color(.systemGray5).opacity(0.5))
        .cornerRadius(8)
    }
}
