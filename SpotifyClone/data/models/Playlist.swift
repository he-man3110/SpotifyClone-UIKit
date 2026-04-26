//
//  Playlist.swift
//  SampleApp
//

import Foundation

struct PlayList: Codable {
    let collaborative: Bool
    let description: String?
    let externalUrls: ExternalUrls
    let href: String
    let id: String
    let images: [SptImage]
    let name: String
    let owner: Owner
    let `public`: Bool
    let snapshotId: String
    let tracks: TotalInfo
    let type: String
    let uri: SpotifyURI

    enum CodingKeys: String, CodingKey {
        case collaborative, description, href, id, images, name, owner, type, uri, tracks
        case externalUrls = "external_urls"
        case `public` = "public"
        case snapshotId = "snapshot_id"
    }
}

struct PlaylistTrack: Codable {
    let addedAt: String?
    let addedBy: [String: String]
    let isLocal: Bool
    let track: Track?

    enum CodingKeys: String, CodingKey {
        case addedAt = "added_at"
        case addedBy = "added_by"
        case isLocal = "is_local"
        case track
    }
}
