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
        switch toolCall.toolType {
        case .imageGenerate, .imageEdit:
            ImageToolCallView(toolCall: toolCall)
        case .none:
            Text("Unknown Tool")
        }
    }
}
