//
//  Track.swift
//  SampleApp
//

import Foundation

struct Track: Codable {
    let album: Album
    let artists: [SimplifiedArtist]
    let availableMarkets: [String]
    let discNumber: Int
    let durationMs: Int
    let explicit: Bool
    let externalIds: ExternalIds
    let externalUrls: ExternalUrls
    let href: String
    let id: SpotifyID
    let isPlayable: Bool?
    let linkedFrom: LinkedFrom?
    let restrictions: Restrictions?
    let name: String
    let popularity: Int
    let previewUrl: String?
    let trackNumber: Int
    let type: String
    let uri: SpotifyURI
    let isLocal: Bool

    enum CodingKeys: String, CodingKey {
        case album, artists, href, id, name, popularity, type, uri, explicit, restrictions
        case availableMarkets = "available_markets"
        case discNumber = "disc_number"
        case durationMs = "duration_ms"
        case externalIds = "external_ids"
        case externalUrls = "external_urls"
        case isPlayable = "is_playable"
        case linkedFrom = "linked_from"
        case previewUrl = "preview_url"
        case trackNumber = "track_number"
        case isLocal = "is_local"
    }
}

// MARK: - Top Item

/// Union type of Artist | Track (mirrors TypeScript's TopItemResponse)
enum TopItem: Codable {
    case artist(Artist)
    case track(Track)

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        // Decode as a raw dict to check `type`
        if let artist = try? container.decode(Artist.self), artist.type == "artist" {
            self = .artist(artist)
        } else {
            let track = try container.decode(Track.self)
            self = .track(track)
        }
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .artist(let a): try container.encode(a)
        case .track(let t): try container.encode(t)
        }
    }
}

enum TopItemType: String, Codable {
    case artists
    case tracks
}
