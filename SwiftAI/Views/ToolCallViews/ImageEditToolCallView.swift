//
//  ImageEditToolCallView.swift
//  SwiftAI
//
//  Created on 06/10/2025.
//

import SwiftUI

struct ImageEditToolCallView: View {
    let toolCall: ToolCall
    
    var body: some View {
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
