//
//  ChatView.swift
//  SwiftAI
//
//  Created on 05/10/2025.
//

import SwiftUI
import PhotosUI
import UIKit

struct ChatView: View {
    @Bindable var service: ChatService
    
    @State private var isFocused: Bool = false
    
    var body: some View {
        ScrollViewReader { proxy in
            ScrollView {
                ForEach(service.messages, id: \.self) { message in
                    MessageRow(message: message)
                        .padding(.vertical, 2)
                }
                .scenePadding(.horizontal)
                
                if service.isLoading {
                    ProgressView()
                        .padding()
                        .frame(maxWidth: .infinity,alignment: .leading)
                }
                
                Color.clear
                    .frame(height: service.expandColor ? 400 : 1)
                    .id("bottom")
            }
            .navigationTitle("Chat")
            .toolbar {
                ChatToolbar(service: service)
            }

            .toolbarTitleDisplayMode(.inline)
            .searchable(text: $service.currentMessageText, isPresented: $isFocused, prompt: "Ask Anything")
            .onSubmit(of: .search) {
              sendMessage(proxy: proxy)
            }
            .safeAreaBar(edge: .bottom) {
                if !service.selectedImageDatas.isEmpty {
                    FlowLayout {
                        ForEach(Array(service.selectedImageDatas.enumerated()), id: \.offset) { index, imageData in
                            if let uiImage = UIImage(data: imageData) {
                                Image(uiImage: uiImage)
                                    .resizable()
                                    .scaledToFill()
                                    .frame(width: 100, height: 100)
                                    .clipShape(.rect(cornerRadius: 8))
                                    .overlay(alignment: .topTrailing) {
                                        Button {
                                            service.selectedImageDatas.remove(at: index)
                                        } label: {
                                            Image(systemName: "xmark")
                                        }
                                        .buttonStyle(.glass)
                                        .controlSize(.mini)
                                        .buttonBorderShape(.circle)
                                        .padding(4)
                                    }
                            }
                        }
                    }
                    .padding(.horizontal)
                    .padding(.vertical, 8)
                }
            }
        }
    }
    
    private func sendMessage(proxy: ScrollViewProxy) {
        isFocused = false
        Task {
            await service.sendMessage(proxy: proxy)
        }
    }
}
