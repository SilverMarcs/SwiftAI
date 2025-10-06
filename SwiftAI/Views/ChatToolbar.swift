//
//  ChatToolbar.swift
//  SwiftAI
//
//  Created by Zabir Raihan on 05/10/2025.
//

import SwiftUI
import PhotosUI

struct ChatToolbar: ToolbarContent {
    @Bindable var service: ChatService
    
    @State private var showSettings = false
    @State private var showPhotosPicker = false
    @State private var selectedPhotos: [PhotosPickerItem] = []

    var body: some ToolbarContent {
        ToolbarItem(placement: .primaryAction) {
            Button {
                showSettings = true
            } label: {
                Image(systemName: "gear")
            }
            .sheet(isPresented: $showSettings) {
                SettingsView()
            }
        }
        
        ToolbarItem(placement: .cancellationAction) {
            Button {
                service.clearMessages()
            } label: {
                Text("Clear")
            }
        }
        
        ToolbarItem(placement: .bottomBar) {
//            Menu {
//                Section {
//                    Button(role: .destructive) {
//                        service.clearMessages()
//                    } label: {
//                        Label("Clear Messages", systemImage: "trash")
//                    }
//                }
//                
//                Button {
//                    showPhotosPicker = true
//                } label: {
//                    Label("Add photo", systemImage: "photo")
//                }
//            } label: {
//                Label("Menu", systemImage: "plus")
//            }
            Button {
                showPhotosPicker = true
            } label: {
                Label("Add photo", systemImage: "plus")
            }
            .photosPicker(isPresented: $showPhotosPicker, selection: $selectedPhotos, maxSelectionCount: 10, matching: .images)
            .onChange(of: selectedPhotos) { _, newValue in
                Task {
                    service.selectedImageDatas = []
                    for photo in newValue {
                        if let data = try? await photo.loadTransferable(type: Data.self) {
                            service.selectedImageDatas.append(data)
                        }
                    }
                }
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
