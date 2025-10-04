//
//  SettingsView.swift
//  SwiftAI
//
//  Created on 05/10/2025.
//

import SwiftUI

struct SettingsView: View {
    @Bindable var settings: AppSettings
    @Environment(\.dismiss) var dismiss
    
    var body: some View {
        NavigationStack {
            Form {
                Section("API Configuration") {
                    SecureField("API Key", text: $settings.apiKey)
                        .textContentType(.password)
                    
                    TextField("Base URL", text: $settings.baseURL)
                        .textContentType(.URL)
                        .autocapitalization(.none)
                        .onChange(of: settings.baseURL) {
                            // Force update when baseURL changes
                            settings.baseURL = settings.baseURL
                        }
                    
                    TextField("Model", text: $settings.model)
                        .autocapitalization(.none)
                }
                
                Section {
                    Text("Parsed as: \(settings.host)\(settings.basePath)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                    
                    Text("Model: \(settings.model)")
                        .font(.caption)
                        .foregroundStyle(.secondary)
                }
            }
            .navigationTitle("Settings")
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
