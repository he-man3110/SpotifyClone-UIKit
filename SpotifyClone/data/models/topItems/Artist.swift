//
//  Artist.swift
//  SampleApp
//

import Foundation

struct Artist: Codable {
    let externalUrls: ExternalUrls
    let followers: TotalInfo
    let genres: [String]
    let href: String
    let id: SpotifyID
    let images: [SptImage]
    let name: String
    let popularity: Int
    let type: String
    let uri: SpotifyURI

    enum CodingKeys: String, CodingKey {
        case href, id, name, popularity, type, uri, genres, images, followers
        case externalUrls = "external_urls"
    }
}

struct SimplifiedArtist: Codable {
    let externalUrls: ExternalUrls
    let href: String
    let id: String
    let name: String
    let type: String
    let uri: SpotifyURI

    enum CodingKeys: String, CodingKey {
        case href, id, name, type, uri
        case externalUrls = "external_urls"
    }
}
