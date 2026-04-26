//
//  SpotifyModels.swift
//  SampleApp
//
//  Common Spotify model types
//

import Foundation

// MARK: - Common

typealias SpotifyURI = String
typealias SpotifyID = String

struct ExternalUrls: Codable {
    let spotify: SpotifyURI
}

struct TotalInfo: Codable {
    let href: String
    let total: Int
}

struct ExternalIds: Codable {
    let isrc: String?
    let ean: String?
    let upc: String?
}

struct Restrictions: Codable {
    let reason: String
}

struct SpotifyContext: Codable {
    let type: String
    let href: String
    let externalUrls: ExternalUrls
    let uri: SpotifyURI

    enum CodingKeys: String, CodingKey {
        case type, href, uri
        case externalUrls = "external_urls"
    }
}

struct LinkedFrom: Codable {}

// MARK: - Image

struct SptImage: Codable {
    let url: String
    let height: Int
    let width: Int
}

// MARK: - Owner

struct Owner: Codable {
    let externalUrls: ExternalUrls
    let href: String
    let id: String
    let type: String
    let uri: SpotifyURI
    let displayName: String

    enum CodingKeys: String, CodingKey {
        case href, id, type, uri
        case externalUrls = "external_urls"
        case displayName = "display_name"
    }
}

// MARK: - List

struct SpotifyList<T: Codable>: Codable {
    let limit: Int
    let offset: Int
    let total: Int
    let items: [T]
}

// MARK: - Access Token

struct AccessTokenResponse: Codable {
    let accessToken: String
    let tokenType: String
    /// Stored as absolute expiry timestamp (ms since epoch) after login
    let expiresIn: Int
    let refreshToken: String
    let scope: String

    enum CodingKeys: String, CodingKey {
        case accessToken = "access_token"
        case tokenType = "token_type"
        case expiresIn = "expires_in"
        case refreshToken = "refresh_token"
        case scope
    }
}

// MARK: - User Profile

struct UserProfile: Codable {
    let country: String
    let displayName: String
    let email: String
    let explicitContent: ExplicitContent
    let externalUrls: ExternalUrls
    let followers: TotalInfo
    let href: String
    let id: String
    let images: [SptImage]
    let product: String
    let type: String
    let uri: String

    enum CodingKeys: String, CodingKey {
        case country, email, href, id, product, type, uri, images, followers
        case displayName = "display_name"
        case explicitContent = "explicit_content"
        case externalUrls = "external_urls"
    }
}

struct ExplicitContent: Codable {
    let filterEnabled: Bool
    let filterLocked: Bool

    enum CodingKeys: String, CodingKey {
        case filterEnabled = "filter_enabled"
        case filterLocked = "filter_locked"
    }
}
