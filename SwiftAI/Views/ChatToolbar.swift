//
//  ChatToolbar.swift
//  SwiftAI
//
//  Created by Zabir Raihan on 05/10/2025.
//

import SwiftUI
import PhotosUI

struct ChatToolbar: ToolbarContent {
    @Bindable var service: OpenAIService
    
    @State private var showSettings = false
    @State private var showPhotosPicker = false
    @State private var selectedPhoto: PhotosPickerItem? = nil

    var body: some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            Button {
                showSettings = true
            } label: {
                Image(systemName: "gear")
            }
            .sheet(isPresented: $showSettings) {
                SettingsView(settings: service.settings)
                    .onDisappear {
                        service.updateClient()
                    }
            }
        }
        
        ToolbarItem(placement: .bottomBar) {
            Menu {
                Section {
                    Button(role: .destructive) {
                        service.clearMessages()
                    } label: {
                        Label("Clear Messages", systemImage: "trash")
                    }
                }
                
                Button {
                    showPhotosPicker = true
                } label: {
                    Label("Add photo", systemImage: "photo")
                }
            } label: {
                Label("Menu", systemImage: "plus")
            }
            .photosPicker(isPresented: $showPhotosPicker, selection: $selectedPhoto, matching: .images)
            .onChange(of: selectedPhoto) { _, newValue in
                service.selectedImage = newValue
            }
        }
        
        ToolbarSpacer(.fixed, placement: .bottomBar)
        
        DefaultToolbarItem(kind: .search, placement: .bottomBar)
        
        if service.isLoading {
            ToolbarSpacer(.fixed, placement: .bottomBar)
            
            ToolbarItem(placement: .bottomBar) {
                Button(role: .destructive) {
    //                        chat.stopStreaming()
                } label: {
                    Image(systemName: "stop.fill")
                        .foregroundStyle(.red)
                }
            }
        }
    }
}
