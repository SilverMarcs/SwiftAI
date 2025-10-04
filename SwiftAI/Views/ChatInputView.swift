//
//  ChatInputView.swift
//  SwiftAI
//
//  Created on 05/10/2025.
//

import SwiftUI
import PhotosUI

struct ChatInputView: View {
    @Binding var messageText: String
    @Binding var selectedImage: PhotosPickerItem?
    @Binding var imageData: Data?
    
    let isLoading: Bool
    let onSend: () -> Void
    
    var body: some View {
        VStack(spacing: 0) {
            Divider()
            
            // Image preview
            if let imageData, let uiImage = UIImage(data: imageData) {
                HStack {
                    Image(uiImage: uiImage)
                        .resizable()
                        .scaledToFit()
                        .frame(height: 60)
                        .cornerRadius(8)
                    
                    Spacer()
                    
                    Button(role: .destructive) {
                        self.imageData = nil
                        selectedImage = nil
                    } label: {
                        Image(systemName: "xmark.circle.fill")
                    }
                }
                .padding(.horizontal)
                .padding(.top, 8)
            }
            
            HStack(alignment: .bottom, spacing: 12) {
                PhotosPicker(selection: $selectedImage, matching: .images) {
                    Image(systemName: "photo")
                        .font(.title2)
                        .foregroundStyle(.blue)
                }
                
                TextField("Message", text: $messageText, axis: .vertical)
                    .textFieldStyle(.roundedBorder)
                    .lineLimit(1...6)
                
                Button(action: onSend) {
                    Image(systemName: "arrow.up.circle.fill")
                        .font(.title2)
                        .foregroundStyle(canSend ? .blue : .gray)
                }
                .disabled(!canSend)
            }
            .padding()
        }
        .onChange(of: selectedImage) { _, newValue in
            Task {
                if let data = try? await newValue?.loadTransferable(type: Data.self) {
                    imageData = data
                }
            }
        }
    }
    
    private var canSend: Bool {
        (!messageText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || imageData != nil) && !isLoading
    }
}
