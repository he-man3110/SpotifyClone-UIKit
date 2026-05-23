//
//  SpotifySDK.swift
//  SampleApp
//
//  Swift port of the TypeScript SpotifySDK DataSource.
//  Uses URLSession (no third-party HTTP library required).
//

import Foundation
import CryptoKit

// MARK: - SDK Request Options

struct SDKListRange {
    var offset: Int?
    var limit: Int?
}

struct AuthURLResult {
    let url: URL
    let codeVerifier: String
}

// MARK: - SpotifySDK

final class SpotifySDK {

    static let shared = SpotifySDK()

    // MARK: - Configuration
    // Replace these with your actual credentials or load from a config file / environment.
    private let clientId     = Bundle.main.infoDictionary?["SpotifyClientID"] as? String
    private let clientSecret = Bundle.main.infoDictionary?["SpotifyClientSecret"] as? String
    private let redirectURI  = "https://www.google.com"

    private let spotifyAccountsBase = "https://accounts.spotify.com"
    private let spotifyAPIBase      = "https://api.spotify.com/v1"

    /// Deduplicates concurrent token refresh calls.
    private var tokenRefreshTask: Task<String, Error>?

    private init() {}

    // MARK: - PKCE Auth URL

    typealias AuthorizationCode = String

    func getAuthURL() throws -> AuthURLResult {
        let codeVerifier = generateCodeVerifier()
        let codeChallenge = try generateCodeChallenge(from: codeVerifier)

        let scope = [
            "user-read-private", "user-read-email",
            "user-read-playback-state", "user-modify-playback-state",
            "user-read-currently-playing", "app-remote-control",
            "user-follow-read", "user-follow-modify",
            "user-read-playback-position", "user-top-read",
            "user-read-recently-played",
            "playlist-read-private", "playlist-read-collaborative"
        ].joined(separator: " ")

        var components = URLComponents(string: "\(spotifyAccountsBase)/authorize")!
        components.queryItems = [
            URLQueryItem(name: "response_type",        value: "code"),
            URLQueryItem(name: "client_id",            value: clientId),
            URLQueryItem(name: "scope",                value: scope),
            URLQueryItem(name: "code_challenge_method", value: "S256"),
            URLQueryItem(name: "code_challenge",       value: codeChallenge),
            URLQueryItem(name: "redirect_uri",         value: redirectURI),
        ]

        guard let url = components.url else { throw SDKError.invalidURL }
        return AuthURLResult(url: url, codeVerifier: codeVerifier)
    }

    // MARK: - Auth

    func login(authorizationCode: String, codeVerifier: String) async throws -> String {
        let url = URL(string: "\(spotifyAccountsBase)/api/token")!
        var body = URLComponents()
        body.queryItems = [
            URLQueryItem(name: "grant_type",    value: "authorization_code"),
            URLQueryItem(name: "code",          value: authorizationCode),
            URLQueryItem(name: "redirect_uri",  value: redirectURI),
            URLQueryItem(name: "client_id",     value: clientId),
            URLQueryItem(name: "code_verifier", value: codeVerifier),
        ]

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
        request.httpBody = body.percentEncodedQuery?.data(using: .utf8)

        let token: AccessTokenResponse = try await perform(request)
        // Store expiry as absolute timestamp in ms
        let withExpiry = AccessTokenResponse(
            accessToken: token.accessToken,
            tokenType: token.tokenType,
            expiresIn: Int(Date().timeIntervalSince1970 * 1_000) + (token.expiresIn * 1_000),
            refreshToken: token.refreshToken,
            scope: token.scope
        )
        try apiCache.set(withExpiry, forKey: CacheKeys.authData, ttl: CacheExpiry.oneMonth)
        return token.accessToken
    }

    func logOut() throws {
        try apiCache.remove(forKey: CacheKeys.authData)
    }

    func isAuthenticated() throws -> Bool {
        return try apiCache.has(key: CacheKeys.authData)
    }

    // MARK: - API Endpoints

    func getUserProfile(refreshCache: Bool = false) async throws -> UserProfile {
        if !refreshCache, let cached: UserProfile = try apiCache.get(forKey: CacheKeys.userProfile) {
            return cached
        }
        let token = try await refreshAndGetToken()
        let profile: UserProfile = try await get("\(spotifyAPIBase)/me", token: token)
        try apiCache.set(profile, forKey: CacheKeys.userProfile, ttl: CacheExpiry.oneMonth)
        return profile
    }

    func getUsersTopItems(type: TopItemType, range: SDKListRange, refreshCache: Bool = false) async throws -> SpotifyList<TopItem> {
        let key = cacheKey(base: "\(CacheKeys.topItems):\(type.rawValue)", offset: range.offset, limit: range.limit)
        if !refreshCache, let cached: SpotifyList<TopItem> = try apiCache.get(forKey: key) {
            return cached
        }
        let token = try await refreshAndGetToken()
        var url = URLComponents(string: "\(spotifyAPIBase)/me/top/\(type.rawValue)")!
        url.queryItems = listRangeQueryItems(range)
        let result: SpotifyList<TopItem> = try await get(url.string!, token: token)
        try apiCache.set(result, forKey: key)
        return result
    }

    func getUsersPlaylists(range: SDKListRange, refreshCache: Bool = false) async throws -> SpotifyList<PlayList> {
        let key = cacheKey(base: CacheKeys.userPlaylists, offset: range.offset, limit: range.limit)
        if !refreshCache, let cached: SpotifyList<PlayList> = try apiCache.get(forKey: key) {
            return cached
        }
        // Need userId from cached profile
        let profile: UserProfile = try await getUserProfile()
        let token = try await refreshAndGetToken()
        var url = URLComponents(string: "\(spotifyAPIBase)/users/\(profile.id)/playlists")!
        url.queryItems = listRangeQueryItems(range)
        let result: SpotifyList<PlayList> = try await get(url.string!, token: token)
        try apiCache.set(result, forKey: key)
        return result
    }

    func getPlaylistTracks(id: SpotifyID, range: SDKListRange, refreshCache: Bool = false) async throws -> SpotifyList<PlaylistTrack> {
        let key = cacheKey(id: id, base: CacheKeys.playlistTracks, offset: range.offset, limit: range.limit)
        if !refreshCache, let cached: SpotifyList<PlaylistTrack> = try apiCache.get(forKey: key) {
            return cached
        }
        let token = try await refreshAndGetToken()
        var url = URLComponents(string: "\(spotifyAPIBase)/playlists/\(id)/items")!
        url.queryItems = listRangeQueryItems(range)
        let result: SpotifyList<PlaylistTrack> = try await get(url.string!, token: token)
        try apiCache.set(result, forKey: key)
        return result
    }

    func getCurrentlyPlayingTrack(ignoreCache: Bool = false) async throws -> CurrentlyPlayingTrackResponse? {
        if !ignoreCache, let cached: CurrentlyPlayingTrackResponse = try apiCache.get(forKey: CacheKeys.currentlyPlaying) {
            return cached
        }
        let token = try await refreshAndGetToken()
        let result: CurrentlyPlayingTrackResponse = try await get("\(spotifyAPIBase)/me/player/currently-playing", token: token)
        try apiCache.set(result, forKey: CacheKeys.currentlyPlaying, ttl: TimeInterval(13))
        return result
    }

    func setTrackProgress(positionMs: Int, deviceId: DeviceId? = nil) async throws -> Bool {
        var components = URLComponents(string: "\(spotifyAPIBase)/me/player/seek")!
        var items = [URLQueryItem(name: "position_ms", value: "\(positionMs)")]
        if let deviceId { items.append(URLQueryItem(name: "device_id", value: deviceId)) }
        components.queryItems = items

        guard let url = components.url else { throw SDKError.invalidURL }
        let token = try await refreshAndGetToken()
        var request = URLRequest(url: url)
        request.httpMethod = "PUT"
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        let (_, response) = try await URLSession.shared.data(for: request)
        return (response as? HTTPURLResponse)?.statusCode == 204
    }

    func getUserDevices(refreshCache: Bool = false) async throws -> [Device] {
        if !refreshCache, let cached: [String: [Device]] = try apiCache.get(forKey: CacheKeys.userDevices) {
            return cached["devices"] ?? []
        }
        let token = try await refreshAndGetToken()
        let result: [String: [Device]] = try await get("\(spotifyAPIBase)/me/player/devices", token: token)
        try apiCache.set(result, forKey: CacheKeys.userDevices)
        return result["devices"] ?? []
    }

    func getRecentlyPlayedTracks(range: SDKListRange, refreshCache: Bool = false) async throws -> RecentlyPlayedResponse {
        if !refreshCache, let cached: RecentlyPlayedResponse = try apiCache.get(forKey: CacheKeys.recentlyPlayed) {
            return cached
        }
        let token = try await refreshAndGetToken()
        var url = URLComponents(string: "\(spotifyAPIBase)/me/player/recently-played")!
        url.queryItems = listRangeQueryItems(range)
        let result: RecentlyPlayedResponse = try await get(url.string!, token: token)
        try apiCache.set(result, forKey: CacheKeys.recentlyPlayed)
        return result
    }

    func getArtists(ids: [SpotifyID], refreshCache: Bool = false) async throws -> [Artist] {
        if !refreshCache, let cached: [String: [Artist]] = try apiCache.get(forKey: CacheKeys.artists) {
            return cached["artists"] ?? []
        }
        let token = try await refreshAndGetToken()
        var url = URLComponents(string: "\(spotifyAPIBase)/artists")!
        url.queryItems = [URLQueryItem(name: "ids", value: ids.joined(separator: ","))]
        let result: [String: [Artist]] = try await get(url.string!, token: token)
        try apiCache.set(result, forKey: CacheKeys.artists)
        return result["artists"] ?? []
    }

    // MARK: - Token Management

    private func refreshAndGetToken() async throws -> String {
        // Deduplicate concurrent refresh calls
        if let ongoing = tokenRefreshTask {
            return try await ongoing.value
        }

        guard let authData: AccessTokenResponse = try apiCache.get(forKey: CacheKeys.authData) else {
            throw SDKError.sessionExpired
        }

        let nowMs = Date().timeIntervalSince1970 * 1_000
        let isExpired = Double(authData.expiresIn) - 120_000 < nowMs

        guard isExpired else {
            return authData.accessToken
        }

        let task = Task<String, Error> { [weak self] in
            guard let self else { throw SDKError.unknown }
            defer { self.tokenRefreshTask = nil }

            var body = URLComponents()
            body.queryItems = [
                URLQueryItem(name: "grant_type",    value: "refresh_token"),
                URLQueryItem(name: "refresh_token", value: authData.refreshToken),
                URLQueryItem(name: "client_id",     value: self.clientId),
            ]

            var request = URLRequest(url: URL(string: "\(self.spotifyAccountsBase)/api/token")!)
            request.httpMethod = "POST"
            request.setValue("application/x-www-form-urlencoded", forHTTPHeaderField: "Content-Type")
            request.httpBody = body.percentEncodedQuery?.data(using: .utf8)

            let refreshed: AccessTokenResponse = try await self.perform(request)
            let withExpiry = AccessTokenResponse(
                accessToken: refreshed.accessToken,
                tokenType: refreshed.tokenType,
                expiresIn: Int(Date().timeIntervalSince1970 * 1_000) + (refreshed.expiresIn * 1_000),
                refreshToken: refreshed.refreshToken,
                scope: refreshed.scope
            )
            try apiCache.set(withExpiry, forKey: CacheKeys.authData, ttl: CacheExpiry.oneMonth)
            return refreshed.accessToken
        }

        tokenRefreshTask = task
        return try await task.value
    }

    // MARK: - HTTP Helpers

    private func get<T: Decodable>(_ urlString: String, token: String) async throws -> T {
        guard let url = URL(string: urlString) else { throw SDKError.invalidURL }
        var request = URLRequest(url: url)
        request.setValue("Bearer \(token)", forHTTPHeaderField: "Authorization")
        return try await perform(request)
    }

    private func perform<T: Decodable>(_ request: URLRequest) async throws -> T {
        let (data, response) = try await URLSession.shared.data(for: request)
        guard let http = response as? HTTPURLResponse else { throw SDKError.invalidResponse }
        guard (200..<300).contains(http.statusCode) else {
            throw SDKError.httpError(statusCode: http.statusCode)
        }
        
        if http.statusCode == 204 {
            throw SDKError.httpError(statusCode: http.statusCode)
        }
        
        
        do {
//            print("Data : ", String(data: data, encoding: .utf8) ?? "Unable to decode data")
            return try JSONDecoder().decode(T.self, from: data)
        } catch let error as DecodingError {
            switch error {
            case .keyNotFound(let key, let context):
                print("❌ Missing key:", key.stringValue)
                print("Context:", context.debugDescription)

            case .typeMismatch(let type, let context):
                print("❌ Type mismatch:", type)
                print("Context:", context.debugDescription)

            case .valueNotFound(let type, let context):
                print("❌ Value not found:", type)
                print("Context:", context.debugDescription)

            case .dataCorrupted(let context):
                print("❌ Data corrupted:", context.debugDescription)

            @unknown default:
                print("❌ Unknown decoding error")
            }
            throw error
        } catch {
            print("❌ Other error:", error)
            throw error
        }
    }

    // MARK: - Utilities

    private func listRangeQueryItems(_ range: SDKListRange) -> [URLQueryItem] {
        var items: [URLQueryItem] = []
        if let offset = range.offset { items.append(URLQueryItem(name: "offset", value: "\(offset)")) }
        if let limit  = range.limit  { items.append(URLQueryItem(name: "limit",  value: "\(limit)")) }
        return items
    }

    private func generateCodeVerifier() -> String {
        var bytes = [UInt8](repeating: 0, count: 64)
        _ = SecRandomCopyBytes(kSecRandomDefault, bytes.count, &bytes)
        return Data(bytes).base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }

    private func generateCodeChallenge(from verifier: String) throws -> String {
        guard let data = verifier.data(using: .utf8) else { throw SDKError.unknown }
        let digest = SHA256.hash(data: data)
        return Data(digest).base64EncodedString()
            .replacingOccurrences(of: "+", with: "-")
            .replacingOccurrences(of: "/", with: "_")
            .replacingOccurrences(of: "=", with: "")
    }
}

// MARK: - JSONDecoder Extension

//extension JSONDecoder {
//    /// Shared decoder configured for Spotify's snake_case API responses.
//    static let spotifyDecoder: JSONDecoder = {
//        let d = JSONDecoder()
//        d.keyDecodingStrategy = .convertFromSnakeCase
//        return d
//    }()
//}

// MARK: - SDK Errors

enum SDKError: LocalizedError {
    case invalidURL
    case invalidResponse
    case httpError(statusCode: Int)
    case sessionExpired
    case unknown

    var errorDescription: String? {
        switch self {
        case .invalidURL:              return "Invalid URL."
        case .invalidResponse:         return "Invalid server response."
        case .httpError(let code):     return "HTTP error: \(code)."
        case .sessionExpired:          return "Session expired. Please log in again."
        case .unknown:                 return "An unknown error occurred."
        }
    }
}
