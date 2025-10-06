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
            GroupBox {
                Label(toolCall.tool.displayName, systemImage: toolCall.tool.symbol)
                    .foregroundStyle(.green.gradient)
                    .padding(-5)
            }
            
            if let result = toolCall.result, !result.data.isEmpty {
                ForEach(result.data, id: \.self) { imageData in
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
