//
//  CacheKeys.swift
//  SampleApp
//
//  Cache key constants and key-builder helpers.
//

import Foundation

enum CacheKeys {
    static let userProfile    = "user_profile"
    static let userSettings   = "user_settings"
    static let appConfig      = "app_config"
    static let recentPlaylists = "recent_playlists"
    static let authData       = "auth_data"
    static let topItems       = "top_items"
    static let userPlaylists  = "user_playlists"
    static let playlistTracks = "playlists_tracks"
    static let userDevices    = "user_devices"
    static let recentlyPlayed = "recently_played"
    static let artists        = "artists"
    static let currentlyPlaying = "currently_playing"
}

// MARK: - Key Builders

/// Appends optional offset/limit to a base key.
/// e.g. "top_items:artists:0:20"
func cacheKey(base: String, offset: Int? = nil, limit: Int? = nil) -> String {
    var key = base
    if let offset { key += ":\(offset)" }
    if let limit  { key += ":\(limit)" }
    return key
}

/// Key for a paginated list scoped to a unique ID.
/// e.g. "playlists_tracks{playlistId}:0:20"
func cacheKey(id: String, base: String, offset: Int? = nil, limit: Int? = nil) -> String {
    let rangeKey = cacheKey(base: "", offset: offset, limit: limit)
    return "\(base){\(id)}\(rangeKey)"
}
