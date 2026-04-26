//
//  RealmKeyValueStorage.swift
//  SampleApp
//
//  Realm-backed implementation of KeyValueStorage.
//  To switch to a different persistence provider, create a new type
//  conforming to `KeyValueStorage` and inject it into `SDKCacheManager`.
//

import Foundation
import RealmSwift

final class RealmKeyValueStorage: KeyValueStorage {

    private let configuration: Realm.Configuration
    private let encoder = JSONEncoder()
    private let decoder = JSONDecoder()

    /// - Parameter configuration: Realm configuration to use. Defaults to the default Realm.
    init(configuration: Realm.Configuration = .defaultConfiguration) {
        self.configuration = configuration
    }

    // MARK: - Private helpers

    private func openRealm() throws -> Realm {
        return try Realm(configuration: configuration)
    }

    private func encode<T: Encodable>(_ value: T) throws -> String {
        let data = try encoder.encode(value)
        guard let string = String(data: data, encoding: .utf8) else {
            throw StorageError.encodingFailed
        }
        return string
    }

    private func decode<T: Decodable>(_ string: String) throws -> T {
        guard let data = string.data(using: .utf8) else {
            throw StorageError.decodingFailed
        }
        return try decoder.decode(T.self, from: data)
    }

    // MARK: - KeyValueStorage

    func set<T: Encodable>(_ value: T, forKey key: String) throws {
        let realm = try openRealm()
        let jsonString = try encode(value)
        let now = Date()

        try realm.write {
            if let existing = realm.object(ofType: RealmKeyValueObject.self, forPrimaryKey: key) {
                existing.value = jsonString
                existing.updatedAt = now
            } else {
                let obj = RealmKeyValueObject()
                obj.key = key
                obj.value = jsonString
                obj.createdAt = now
                obj.updatedAt = now
                realm.add(obj)
            }
        }
    }

    func get<T: Decodable>(forKey key: String) throws -> T? {
        let realm = try openRealm()
        guard let obj = realm.object(ofType: RealmKeyValueObject.self, forPrimaryKey: key) else {
            return nil
        }
        return try decode(obj.value)
    }

    func has(key: String) throws -> Bool {
        let realm = try openRealm()
        return realm.object(ofType: RealmKeyValueObject.self, forPrimaryKey: key) != nil
    }

    func remove(forKey key: String) throws {
        let realm = try openRealm()
        try realm.write {
            if let obj = realm.object(ofType: RealmKeyValueObject.self, forPrimaryKey: key) {
                realm.delete(obj)
            }
        }
    }

    func clear() throws {
        let realm = try openRealm()
        try realm.write {
            realm.delete(realm.objects(RealmKeyValueObject.self))
        }
    }

    func keys() throws -> [String] {
        let realm = try openRealm()
        return Array(realm.objects(RealmKeyValueObject.self).map { $0.key })
    }

    func size() throws -> Int {
        let realm = try openRealm()
        return realm.objects(RealmKeyValueObject.self).count
    }

    func getMultiple<T: Decodable>(forKeys keys: [String]) throws -> [String: T?] {
        let realm = try openRealm()
        var result: [String: T?] = [:]
        for key in keys {
            if let obj = realm.object(ofType: RealmKeyValueObject.self, forPrimaryKey: key) {
                result[key] = try? decode(obj.value)
            } else {
                result[key] = nil
            }
        }
        return result
    }

    func setMultiple<T: Encodable>(_ items: [String: T]) throws {
        let realm = try openRealm()
        let now = Date()

        try realm.write {
            for (key, value) in items {
                let jsonString = (try? encode(value)) ?? ""
                if let existing = realm.object(ofType: RealmKeyValueObject.self, forPrimaryKey: key) {
                    existing.value = jsonString
                    existing.updatedAt = now
                } else {
                    let obj = RealmKeyValueObject()
                    obj.key = key
                    obj.value = jsonString
                    obj.createdAt = now
                    obj.updatedAt = now
                    realm.add(obj)
                }
            }
        }
    }

    func removeMultiple(forKeys keys: [String]) throws {
        let realm = try openRealm()
        try realm.write {
            for key in keys {
                if let obj = realm.object(ofType: RealmKeyValueObject.self, forPrimaryKey: key) {
                    realm.delete(obj)
                }
            }
        }
    }
}

// MARK: - Errors

enum StorageError: LocalizedError {
    case encodingFailed
    case decodingFailed

    var errorDescription: String? {
        switch self {
        case .encodingFailed: return "Failed to encode value to JSON."
        case .decodingFailed: return "Failed to decode value from JSON."
        }
    }
}
