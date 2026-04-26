//
//  KeyValueStorage.swift
//  SampleApp
//
//  Protocol for key-value storage. Swap implementations (Realm, UserDefaults, etc.)
//  by conforming a new type to this protocol.
//

import Foundation

/// Protocol for key-value storage operations.
/// All values are JSON-serialized before storing, so they must be `Codable`.
protocol KeyValueStorage {
    /// Store a `Codable` value under `key`.
    func set<T: Encodable>(_ value: T, forKey key: String) throws

    /// Retrieve a `Codable` value for `key`. Returns `nil` if not found.
    func get<T: Decodable>(forKey key: String) throws -> T?

    /// Returns `true` if a value exists for `key`.
    func has(key: String) throws -> Bool

    /// Remove the value for `key`.
    func remove(forKey key: String) throws

    /// Remove all stored values.
    func clear() throws

    /// All stored keys.
    func keys() throws -> [String]

    /// Number of stored items.
    func size() throws -> Int

    /// Retrieve multiple values at once. Missing keys map to `nil`.
    func getMultiple<T: Decodable>(forKeys keys: [String]) throws -> [String: T?]

    /// Store multiple key-value pairs at once.
    func setMultiple<T: Encodable>(_ items: [String: T]) throws

    /// Remove multiple keys at once.
    func removeMultiple(forKeys keys: [String]) throws
}
