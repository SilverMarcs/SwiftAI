//
//  SettingsView.swift
//  SwiftAI
//
//  Created on 05/10/2025.
//

import SwiftUI

struct SettingsView: View {
    @Environment(\.dismiss) var dismiss
    
    @AppStorage("apiKey") private var apiKey = ""
    @AppStorage("baseURL") private var baseURL = "https://api.openai.com/v1"
    @AppStorage("model") private var model = "gpt-5-mini"
    @AppStorage("wavespeedApiKey") private var wavespeedApiKey = ""
    
    var body: some View {
        NavigationStack {
            Form {
                Section("OpenAI Configuration") {
                    TextField("API Key", text: $apiKey)
                        .textContentType(.password)
                    
                    TextField("Base URL", text: $baseURL)
                        .textContentType(.URL)
                        .autocapitalization(.none)
                    
                    TextField("Model", text: $model)
                        .autocapitalization(.none)
                }
                
                Section("Wavespeed Configuration") {
                    TextField("API Key", text: $wavespeedApiKey)
                        .textContentType(.password)
                }
                .headerProminence(.increased)
            }
            .navigationTitle("Settings")
            .toolbarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .confirmationAction) {
                    Button("Done") {
                        dismiss()
                    }
                }
            }
        }
    }
}
