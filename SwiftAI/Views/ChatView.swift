//
//  ChatView.swift
//  SwiftAI
//
//  Created on 05/10/2025.
//

import SwiftUI
import PhotosUI

struct ChatView: View {
    let service: OpenAIService
    
    @State private var messageText = ""
    @State private var selectedImage: PhotosPickerItem?
    @State private var imageData: Data?
    @State private var showSettings = false
    
    var body: some View {
        VStack(spacing: 0) {
            // Messages list
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 16) {
                        ForEach(service.messages) { message in
                            MessageRow(message: message)
                            .id(message.id)
                        }
                        
                        if service.isLoading {
                            HStack {
                                ProgressView()
                                    .padding(.leading)
                                Spacer()
                            }
                        }
                        
                        if let error = service.error {
                            Text("Error: \(error)")
                                .foregroundStyle(.red)
                                .padding()
                        }
                    }
                    .padding(.vertical)
                }
                .onChange(of: service.messages.count) { _, _ in
                    if let lastMessage = service.messages.last {
                        withAnimation {
                            proxy.scrollTo(lastMessage.id, anchor: .bottom)
                        }
                    }
                }
            }
            
            // Input area
            ChatInputView(
                messageText: $messageText,
                selectedImage: $selectedImage,
                imageData: $imageData,
                isLoading: service.isLoading,
                onSend: sendMessage
            )
        }
        .navigationTitle("SwiftAI Chat")
        .toolbar {
            ToolbarItem(placement: .primaryAction) {
                Button {
                    showSettings = true
                } label: {
                    Image(systemName: "gear")
                }
            }
            
            ToolbarItem(placement: .secondaryAction) {
                Button(role: .destructive) {
                    service.clearMessages()
                } label: {
                    Label("Clear", systemImage: "trash")
                }
                .disabled(service.messages.isEmpty)
            }
        }
        .sheet(isPresented: $showSettings) {
            SettingsView(settings: service.settings)
                .onDisappear {
                    service.updateClient()
                }
        }
    }
    
    private func sendMessage() {
        let text = messageText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty || imageData != nil else { return }
        
        let currentImageData = imageData
        
        Task {
            await service.sendMessage(
                content: text.isEmpty ? "What's in this image?" : text,
                imageData: currentImageData
            )
        }
        
        messageText = ""
        imageData = nil
        selectedImage = nil
    }
}
