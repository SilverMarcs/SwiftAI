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
        switch toolCall.name {
        case "generate_image", "edit_image":
            ImageToolCallView(toolCall: toolCall)
        default:
            Text("Unknown Tool")
        }
    }
}
