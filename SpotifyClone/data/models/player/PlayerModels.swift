//
//  PlayerModels.swift
//  SampleApp
//

import Foundation

// MARK: - Device

typealias DeviceId = String

struct Device: Codable {
    let id: DeviceId
    let isActive: Bool
    let isPrivateSession: Bool
    let isRestricted: Bool
    let name: String
    let type: String
    let volumePercent: Int?
    let supportsVolume: Bool

    enum CodingKeys: String, CodingKey {
        case id, name, type
        case isActive = "is_active"
        case isPrivateSession = "is_private_session"
        case isRestricted = "is_restricted"
        case volumePercent = "volume_percent"
        case supportsVolume = "supports_volume"
    }
}

// MARK: - Playback Actions

struct PlaybackActions: Codable {
    let interruptingPlayback: Bool?
    let pausing: Bool?
    let resuming: Bool?
    let seeking: Bool?
    let skippingNext: Bool?
    let skippingPrev: Bool?
    let togglingRepeatContext: Bool?
    let togglingShuffle: Bool?
    let togglingRepeatTrack: Bool?
    let transferringPlayback: Bool?

    enum CodingKeys: String, CodingKey {
        case pausing, resuming, seeking
        case interruptingPlayback = "interrupting_playback"
        case skippingNext = "skipping_next"
        case skippingPrev = "skipping_prev"
        case togglingRepeatContext = "toggling_repeat_context"
        case togglingShuffle = "toggling_shuffle"
        case togglingRepeatTrack = "toggling_repeat_track"
        case transferringPlayback = "transferring_playback"
    }
}

// MARK: - Currently Playing

enum RepeatState: String, Codable {
    case off, context, track
}

enum CurrentlyPlayingType: String, Codable {
    case track, episode, ad, unknown
}

struct CurrentlyPlayingTrackResponse: Codable {
    let device: Device?
    let repeatState: RepeatState?
    let shuffleState: Bool?
    let context: SpotifyContext?
    let timestamp: Int
    let progressMs: Int?
    let isPlaying: Bool
    let item: Track?
    let currentlyPlayingType: CurrentlyPlayingType?
    let actions: PlaybackActions?

    enum CodingKeys: String, CodingKey {
        case device, context, timestamp, actions
        case repeatState = "repeat_state"
        case shuffleState = "shuffle_state"
        case progressMs = "progress_ms"
        case isPlaying = "is_playing"
        case item
        case currentlyPlayingType = "currently_playing_type"
    }
}

// MARK: - Recently Played

struct RecentlyPlayedResponse: Codable {
    let href: String
    let limit: Int
    let next: String?
    let total: Int?
    let items: [PlayHistoryObject]
}

struct PlayHistoryObject: Codable {
    let track: Track
    let playedAt: String
    let context: PlayContext?

    enum CodingKeys: String, CodingKey {
        case track, context
        case playedAt = "played_at"
    }
}

struct PlayContext: Codable {
    let type: String
    let href: String
    let externalUrls: ExternalUrls
    let uri: SpotifyURI

    enum CodingKeys: String, CodingKey {
        case type, href, uri
        case externalUrls = "external_urls"
    }
}
