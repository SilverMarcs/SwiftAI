//
//  SearchInputView.swift
//  SwiftAI
//
//  Created by Zabir Raihan on 05/10/2025.
//

import SwiftUI

struct SearchInputView: View {
    @Binding var messageText: String
    let onSend: () -> Void
    
    @Environment(\.dismiss) var dismiss
    @FocusState private var isFocused
    
    var body: some View {
        Form {
            TextField("Ask Anything", text: $messageText, axis: .vertical)
                .focused($isFocused)
                .onSubmit {
                    onSend()
                    dismiss()
                }
                .task {
                    isFocused.toggle()
                }
        }
    }
}
