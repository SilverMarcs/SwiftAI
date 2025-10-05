//
//  ImageGenerateToolCallView.swift
//  SwiftAI
//
//  Created on 06/10/2025.
//

import SwiftUI

struct ImageToolCallView: View {
    let toolCall: ToolCall
    
    var body: some View {
        VStack(alignment: .leading, spacing: 8) {
            Label(toolCall.name, systemImage: "photo.badge.plus.fill")
            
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
            }
        }
    }
}
