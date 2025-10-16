//
//  CreatorAIApp.swift
//  CreatorAI
//
//  Created by Mike K on 10/16/25.
//

import SwiftUI

@main
struct CreatorAIApp: App {
    @StateObject private var themeManager = ThemeManager()
    
    init() {
        // Force SupabaseManager to initialize
        _ = SupabaseManager.shared
    }
    
//    init() {
//        // Print all loaded font families and names
//        for family in UIFont.familyNames.sorted() {
//            print("Family: \(family)")
//            for name in UIFont.fontNames(forFamilyName: family) {
//                print("    Font: \(name)")
//            }
//        }
//    }

    var body: some Scene {
        WindowGroup {
            ContentView()
                .environmentObject(themeManager)
                .preferredColorScheme(themeManager.colorScheme)
        }
    }
}
