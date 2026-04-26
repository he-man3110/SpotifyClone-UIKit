//
//  Album.swift
//  SampleApp
//

import Foundation

struct Album: Codable {
    let albumType: String
    let totalTracks: Int
    let availableMarkets: [String]
    let externalUrls: ExternalUrls
    let href: String
    let id: SpotifyID
    let images: [SptImage]
    let name: String
    let releaseDate: String
    let releaseDatePrecision: String?
    let restrictions: Restrictions?
    let type: String
    let uri: SpotifyURI
    let artists: [SimplifiedArtist]

    enum CodingKeys: String, CodingKey {
        case href, id, name, type, uri, images, restrictions, artists
        case albumType = "album_type"
        case totalTracks = "total_tracks"
        case availableMarkets = "available_markets"
        case externalUrls = "external_urls"
        case releaseDate = "release_date"
        case releaseDatePrecision = "release_date_precision"
    }
}
