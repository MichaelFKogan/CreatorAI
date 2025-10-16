//
//  MediaService.swift
//  CreatorAI
//
import Foundation
#if canImport(Supabase)
import Supabase

final class MediaService {
    static let shared = MediaService()
    private init() {}
    
    // Configure these names to match your Supabase Storage setup
    private let videosBucket = "videos"
    private let imagesBucket = "images"
    private let publicPath = ""
    
    /// Lists latest media items from Supabase Storage using public buckets.
    /// This uses the storage list API and constructs public URLs for display.
    func fetchLatestMedia(limit: Int = 20) async throws -> [MediaItem] {
        guard let client = SupabaseManager.shared.client else { return [] }
        
        async let videos = try listObjects(client: client, bucket: videosBucket, type: .video, limit: limit)
//        async let images = try listObjects(client: client, bucket: imagesBucket, type: .image, limit: limit)
        
//        var items = try await videos + images
        var items = try await videos 
        items.sort { $0.createdAt > $1.createdAt }
        if items.count > limit { items = Array(items.prefix(limit)) }
        return items
    }
    
    private func listObjects(client: SupabaseClient, bucket: String, type: MediaType, limit: Int) async throws -> [MediaItem] {
        let storage = client.storage.from(bucket)
        print("📂 Listing bucket: \(bucket)/\(publicPath)")
        do {
            let objects = try await storage.list(path: publicPath)
            print("✅ \(bucket): Found \(objects.count) objects")
            for o in objects { print("   - \(o.name)") }
            let mapper = MediaItemMapper(bucket: bucket, type: type, client: client)
            return objects.compactMap { mapper.map(object: $0) }
        } catch {
            print("❌ Error listing \(bucket): \(error)")
            throw error
        }
    }

}

private struct MediaItemMapper {
    let bucket: String
    let type: MediaType
    let client: SupabaseClient
    
    func map(object: FileObject) -> MediaItem? {
        // object.name includes the relative path; build public URL
        let path = object.name
        let publicURL = try? client.storage.from(bucket).getPublicURL(path: path)
        guard let publicURL = publicURL else { return nil }
        
        let thumbURL = thumbnailURL(for: publicURL)
        
        // Use createdAt from FileObject, fallback to now if nil
        let createdAt = object.createdAt ?? Date()
        
        return MediaItem(
            id: UUID(),
            type: type,
            title: (path as NSString).lastPathComponent,
            thumbnailURL: thumbURL,
            mediaURL: publicURL,
            createdAt: createdAt
        )
    }
    
    private func thumbnailURL(for mediaURL: URL) -> URL? {
        // If you generate thumbnails, place alongside media with -thumb suffix
        // Placeholder: return mediaURL for images, nil for videos
        switch type {
        case .image:
            return mediaURL
        case .video:
            return nil
        }
    }
}

#else
final class MediaService {
    static let shared = MediaService()
    private init() {}
    func fetchLatestMedia(limit: Int = 20) async throws -> [MediaItem] { [] }
}
#endif
