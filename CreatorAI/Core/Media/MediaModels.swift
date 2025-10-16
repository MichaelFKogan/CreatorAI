//
//  MediaModels.swift
//  CreatorAI
//

import Foundation

enum MediaType: String, Codable, CaseIterable {
    case video
    case image
}

struct MediaItem: Identifiable, Codable, Hashable {
    let id: UUID
    let type: MediaType
    let title: String
    let thumbnailURL: URL?
    let mediaURL: URL
    let createdAt: Date
}


