//
//  InMemoryStorage.swift
//  SampleApp
//
//  In-memory KeyValueStorage — useful for tests or previews.
//

import Foundation

final class InMemoryStorage: KeyValueStorage {

    private var store: [String: Data] = [:]
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    func set<T: Encodable>(_ value: T, forKey key: String) throws {
        store[key] = try encoder.encode(value)
    }

    func get<T: Decodable>(forKey key: String) throws -> T? {
        guard let data = store[key] else { return nil }
        return try decoder.decode(T.self, from: data)
    }

    func has(key: String) throws -> Bool {
        return store[key] != nil
    }

    func remove(forKey key: String) throws {
        store.removeValue(forKey: key)
    }

    func clear() throws {
        store.removeAll()
    }

    func keys() throws -> [String] {
        return Array(store.keys)
    }

    func size() throws -> Int {
        return store.count
    }

    func getMultiple<T: Decodable>(forKeys keys: [String]) throws -> [String: T?] {
        var result: [String: T?] = [:]
        for key in keys {
            result[key] = try get(forKey: key)
        }
        return result
    }

    func setMultiple<T: Encodable>(_ items: [String: T]) throws {
        for (key, value) in items {
            try set(value, forKey: key)
        }
    }

    func removeMultiple(forKeys keys: [String]) throws {
        for key in keys {
            store.removeValue(forKey: key)
        }
    }
}
