//
//  SwiftAIApp.swift
//  SwiftAI
//
//  Created by Zabir Raihan on 04/10/2025.
//

import SwiftUI

@main
struct SwiftAIApp: App {
    @State private var settings = AppSettings()
    
    var body: some Scene {
        WindowGroup {
            ContentView(settings: settings)
        }
    }
}
