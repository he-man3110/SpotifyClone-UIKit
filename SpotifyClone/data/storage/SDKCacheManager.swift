//
//  SDKCacheManager.swift
//  SampleApp
//
//  High-level cache abstraction over any KeyValueStorage provider.
//  Supports TTL, namespacing, expiry cleanup, and batch operations.
//

import Foundation

// MARK: - Cache Entry

/// Wraps a cached value with an expiry timestamp.
struct CacheEntry<T: Codable>: Codable {
    let value: T
    /// Unix timestamp in milliseconds. 0 = never expires.
    let expiresAt: TimeInterval
}

// MARK: - Cache Expiry Constants

enum CacheExpiry {
    static let oneHour:   TimeInterval = 60 * 60 * 1_000
    static let oneDay:    TimeInterval = 24 * 60 * 60 * 1_000
    static let oneWeek:   TimeInterval = 7 * 24 * 60 * 60 * 1_000
    static let oneMonth:  TimeInterval = 30 * 24 * 60 * 60 * 1_000

    static func afterSeconds(_ value: TimeInterval) -> TimeInterval {
        return value * 1_000
    }
}

// MARK: - SDKCacheManager

final class SDKCacheManager {

    private let storage: KeyValueStorage
    private let keyPrefix: String
    private let defaultTTL: TimeInterval // ms, 0 = no expiry

    /// - Parameters:
    ///   - storage: Any `KeyValueStorage` conforming type (Realm, InMemory, etc.)
    ///   - keyPrefix: Namespace prefix applied to every key, e.g. `"api:"`.
    ///   - defaultTTL: Default time-to-live in milliseconds. Pass `0` for no expiry.
    init(storage: KeyValueStorage, keyPrefix: String = "sdk_cache:", defaultTTL: TimeInterval = 0) {
        self.storage = storage
        self.keyPrefix = keyPrefix
        self.defaultTTL = defaultTTL
    }

    // MARK: - Private Helpers

    private func prefixedKey(_ key: String) -> String {
        return "\(keyPrefix)\(key)"
    }

    private func nowMs() -> TimeInterval {
        return Date().timeIntervalSince1970 * 1_000
    }

    private func expiresAt(ttl: TimeInterval?) -> TimeInterval {
        let effective = ttl ?? defaultTTL
        guard effective > 0 else { return 0 }
        return nowMs() + effective
    }

    private func isExpired(_ entry: CacheEntry<some Any>) -> Bool {
        guard entry.expiresAt > 0 else { return false }
        return nowMs() > entry.expiresAt
    }

    // MARK: - Core Operations

    /// Store a `Codable` value with an optional TTL (in milliseconds).
    func set<T: Codable>(_ value: T, forKey key: String, ttl: TimeInterval? = nil) throws {
        let entry = CacheEntry(value: value, expiresAt: expiresAt(ttl: ttl))
        try storage.set(entry, forKey: prefixedKey(key))
    }

    /// Retrieve a value. Returns `nil` if missing or expired.
    func get<T: Codable>(forKey key: String) throws -> T? {
        let pKey = prefixedKey(key)
        guard let entry: CacheEntry<T> = try storage.get(forKey: pKey) else { return nil }
        if isExpired(entry) {
            try? storage.remove(forKey: pKey)
            return nil
        }
        return entry.value
    }

    /// Returns `true` if a non-expired value exists for `key`.
    func has(key: String) throws -> Bool {
        let value: AnyCodable? = try get(forKey: key)
        return value != nil
    }

    /// Remove a specific key.
    func remove(forKey key: String) throws {
        try storage.remove(forKey: prefixedKey(key))
    }

    /// Clear all entries under this manager's prefix.
    func clear() throws {
        let allKeys = try storage.keys()
        let ours = allKeys.filter { $0.hasPrefix(keyPrefix) }
        try storage.removeMultiple(forKeys: ours)
    }

    /// Remove all expired entries under this prefix.
    func cleanup() throws {
        let allKeys = try storage.keys()
        let ours = allKeys.filter { $0.hasPrefix(keyPrefix) }
        var expired: [String] = []
        for pKey in ours {
            if let entry: CacheEntry<AnyCodable> = try? storage.get(forKey: pKey), isExpired(entry) {
                expired.append(pKey)
            }
        }
        if !expired.isEmpty {
            try storage.removeMultiple(forKeys: expired)
        }
    }

    // MARK: - Batch Operations

    /// Retrieve multiple keys at once.
    func getMultiple<T: Codable>(forKeys keys: [String]) throws -> [String: T?] {
        let prefixed = keys.map { prefixedKey($0) }
        let raw: [String: CacheEntry<T>?] = try storage.getMultiple(forKeys: prefixed)
        var result: [String: T?] = [:]
        var expiredKeys: [String] = []

        for (i, key) in keys.enumerated() {
            let pKey = prefixed[i]
            if let entry = raw[pKey] as? CacheEntry<T> {
                if isExpired(entry) {
                    result[key] = nil
                    expiredKeys.append(pKey)
                } else {
                    result[key] = entry.value
                }
            } else {
                result[key] = nil
            }
        }

        if !expiredKeys.isEmpty {
            try? storage.removeMultiple(forKeys: expiredKeys)
        }

        return result
    }

    /// Store multiple key-value pairs at once.
    func setMultiple<T: Codable>(_ items: [String: T], ttl: TimeInterval? = nil) throws {
        let exp = expiresAt(ttl: ttl)
        var entries: [String: CacheEntry<T>] = [:]
        for (key, value) in items {
            entries[prefixedKey(key)] = CacheEntry(value: value, expiresAt: exp)
        }
        try storage.setMultiple(entries)
    }
}

// MARK: - AnyCodable (lightweight type-erased Codable for has/cleanup)

/// Minimal type-erased Codable wrapper used internally for expiry checks.
struct AnyCodable: Codable {
    private let _encode: (Encoder) throws -> Void
    let value: Any

    init<T: Codable>(_ wrapped: T) {
        self.value = wrapped
        self._encode = { encoder in try wrapped.encode(to: encoder) }
    }

    init(from decoder: Decoder) throws {
        // Decode as a raw JSON value for expiry-check purposes
        if let bool   = try? decoder.singleValueContainer().decode(Bool.self)   { self.init(bool);   return }
        if let int    = try? decoder.singleValueContainer().decode(Int.self)    { self.init(int);    return }
        if let double = try? decoder.singleValueContainer().decode(Double.self) { self.init(double); return }
        if let string = try? decoder.singleValueContainer().decode(String.self) { self.init(string); return }
        self.init("")
    }

    func encode(to encoder: Encoder) throws {
        try _encode(encoder)
    }
}

// MARK: - Singleton Instances

/// Realm-backed storage shared across all cache managers.
private let realmStorage: KeyValueStorage = RealmKeyValueStorage()

/// API response cache — 24-hour default TTL.
let apiCache = SDKCacheManager(storage: realmStorage, keyPrefix: "api:", defaultTTL: CacheExpiry.oneDay)

/// User data cache — 30-minute default TTL.
let userCache = SDKCacheManager(storage: realmStorage, keyPrefix: "user:", defaultTTL: 30 * 60 * 1_000)

/// Settings cache — no expiry.
let settingsCache = SDKCacheManager(storage: realmStorage, keyPrefix: "settings:", defaultTTL: 0)
