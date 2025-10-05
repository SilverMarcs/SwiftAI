//
//  ContentView.swift
//  SwiftAI
//
//  Created by Zabir Raihan on 04/10/2025.
//

import SwiftUI

struct ContentView: View {
    var body: some View {
        NavigationStack {
            ChatView(service: OpenAIService())
        }
    }
}

#Preview {
    ContentView()
}
