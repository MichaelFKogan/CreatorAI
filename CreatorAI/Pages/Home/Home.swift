//
//  Home.swift
//  CreatorAI
//
//  Created by Mike K on 10/16/25.
//

import SwiftUI
import AVKit

// MARK: - Home ViewModel
final class HomeViewModel: ObservableObject {
    @Published var featured: [MediaItem] = []
    @Published var newReleases: [MediaItem] = []
    @Published var isLoading = false
    @Published var errorMessage: String?

    @MainActor
    func load() async {
        guard !isLoading else { return }
        isLoading = true
        defer { isLoading = false }
        
        // --- ADD THIS CHECK ---
        if SupabaseManager.shared.client == nil {
            print("❌ ERROR: Supabase client is NIL. Check SupabaseConfig.plist and Info.plist.")
            self.errorMessage = "Configuration Error: Supabase client not initialized."
            isLoading = false
            return
        }
        // ----------------------
        
        do {
            let items = try await MediaService.shared.fetchLatestMedia(limit: 20)
            self.featured = Array(items.prefix(10))
            self.newReleases = Array(items.suffix(10))
        } catch {
            self.errorMessage = error.localizedDescription
        }
    }
}

struct Home: View {
    @EnvironmentObject var themeManager: ThemeManager
    
    @StateObject private var viewModel = HomeViewModel()

    var body: some View {
        NavigationView {
            ScrollView {
                VStack(spacing: 20) {
                    Text("Welcome to The AI Photo Generator")
                        .font(.largeTitle)
                        .fontWeight(.bold)
                        .multilineTextAlignment(.center)
                        .padding(.top)
                    
                    Text("Transform your images and create amazing content with AI")
                        .font(.subheadline)
                        .foregroundColor(.secondary)
                        .multilineTextAlignment(.center)
                        .padding(.horizontal)

                    // Featured Row
                    VStack(alignment: .leading, spacing: 12) {
                        Text("Featured")
                            .font(.headline)
                            .padding(.horizontal)

                        ScrollView(.horizontal, showsIndicators: false) {
                            HStack(spacing: 12) {
                                if viewModel.featured.isEmpty {
                                    ForEach(0..<10, id: \.self) { _ in
                                        VideoPlaceholder()
                                    }
                                } else {
                                    ForEach(viewModel.featured, id: \.id) { item in
                                        VideoThumbnail(item: item)
                                    }
                                }
                            }
                            .padding(.horizontal)
                        }
                    }

//                    // New Releases Row
//                    VStack(alignment: .leading, spacing: 12) {
//                        Text("New Releases")
//                            .font(.headline)
//                            .padding(.horizontal)
//
//                        ScrollView(.horizontal, showsIndicators: false) {
//                            HStack(spacing: 12) {
//                                if viewModel.newReleases.isEmpty {
//                                    ForEach(0..<10, id: \.self) { _ in
//                                        VideoPlaceholder()
//                                    }
//                                } else {
//                                    ForEach(viewModel.newReleases, id: \.id) { item in
//                                        VideoThumbnail(item: item)
//                                    }
//                                }
//                            }
//                            .padding(.horizontal)
//                        }
//                    }
                }
            }
//            .navigationTitle("Home")
            .toolbar {
                ToolbarItem(placement: .navigationBarTrailing) {
                    Button(action: {
                        themeManager.toggleTheme()
                    }) {
                        Image(systemName: themeManager.isDarkMode ? "sun.max.fill" : "moon.fill")
                            .foregroundColor(.primary)
                    }
                }
            }
            .task {
                await viewModel.load()
            }
        }
    }
}

struct VideoPlaceholder: View {
    @Environment(\.colorScheme) var colorScheme
    @State private var animate = false

    var body: some View {
        ZStack {
            RoundedRectangle(cornerRadius: 12, style: .continuous)
                .fill(Color.gray.opacity(colorScheme == .dark ? 0.25 : 0.15))
                .overlay(
                    RoundedRectangle(cornerRadius: 12, style: .continuous)
                        .stroke(Color.gray.opacity(0.25))
                )

            // Shimmer gradient sweep
            GeometryReader { proxy in
                let width = proxy.size.width

                Rectangle()
                    .fill(
                        LinearGradient(
                            gradient: Gradient(colors: [
                                Color.white.opacity(0.0),
                                Color.white.opacity(colorScheme == .dark ? 0.10 : 0.25),
                                Color.white.opacity(0.0)
                            ]),
                            startPoint: .leading,
                            endPoint: .trailing
                        )
                    )
                    .frame(width: width * 0.35)
                    .offset(x: animate ? width : -width)
                    .animation(
                        .linear(duration: 1.2)
                            .repeatForever(autoreverses: false),
                        value: animate
                    )
            }
            .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
        }
        .frame(width: 160, height: 236)
        .onAppear { animate = true }
    }
}
