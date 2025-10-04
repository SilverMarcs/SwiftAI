//
//  ContentView.swift
//  SwiftAI
//
//  Created by Zabir Raihan on 04/10/2025.
//

import SwiftUI

struct ContentView: View {
    let settings: AppSettings
    @State private var service: OpenAIService?
    
    var body: some View {
        NavigationStack {
            if let service {
                ChatView(service: service)
            } else {
                ProgressView()
            }
        }
        .onAppear {
            if service == nil {
                service = OpenAIService(settings: settings)
            }
        }
    }
}

#Preview {
    ContentView(settings: AppSettings())
}
