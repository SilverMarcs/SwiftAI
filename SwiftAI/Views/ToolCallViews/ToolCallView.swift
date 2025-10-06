//
//  ToolCallView.swift
//  SwiftAI
//
//  Created by Zabir Raihan on 05/10/2025.
//

import SwiftUI

struct ToolCallView: View {
    let toolCall: ToolCall
    
    var body: some View {
        switch toolCall.tool {
        case .generateImage, .editImage:
            ImageToolCallView(toolCall: toolCall)
        }
    }
}
