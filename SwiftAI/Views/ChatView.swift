//
//  ChatView.swift
//  SwiftAI
//
//  Created on 05/10/2025.
//

import SwiftUI
import PhotosUI

struct ChatView: View {
    @Bindable var service: OpenAIService
    
    @State private var isFocused: Bool = false
    
    var body: some View {
        // Messages list
        ScrollViewReader { proxy in
            ScrollView {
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
            .contentMargins(5)
            .onChange(of: service.messages.count) { _, _ in
                if let lastMessage = service.messages.last {
                    withAnimation {
                        proxy.scrollTo(lastMessage.id, anchor: .bottom)
                    }
                }
            }
        }
        .toolbarTitleDisplayMode(.inline)
        .searchable(text: $service.currentMessageText, isPresented: $isFocused, prompt: "Ask Anything")
        .onSubmit(of: .search) {
            sendMessage()
        }
        .safeAreaBar(edge: .bottom) {
            if service.selectedImage != nil {
                Image(systemName: "photo")
                    .imageScale(.large)
                    .padding()
                    .background(.background.secondary, in: .rect(cornerRadius: 12))
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                    .frame(alignment: .leading)
                    .overlay(alignment: .topTrailing) {
                        Button {
                            service.selectedImage = nil
                        } label: {
                            Image(systemName: "xmark.circle.fill")
                        }
                        .padding(4)
                    }
            }
        }
        .navigationTitle("Chat")
        .toolbar {
            ChatToolbar(service: service)
        }
    }
    
    private func sendMessage() {
        Task {
            await service.sendMessage()
        }
    }
}
