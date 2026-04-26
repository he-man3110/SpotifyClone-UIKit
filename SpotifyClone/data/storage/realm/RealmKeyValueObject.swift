//
//  RealmKeyValueObject.swift
//  SampleApp
//
//  Realm Object that stores a single key-value pair as JSON strings.
//

import Foundation
import RealmSwift

final class RealmKeyValueObject: Object {
    @Persisted(primaryKey: true) var key: String = ""
    @Persisted var value: String = ""
    @Persisted var createdAt: Date = Date()
    @Persisted var updatedAt: Date = Date()
}
