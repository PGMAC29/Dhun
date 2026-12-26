//  SavedValue.swift
//  Author: Prakritish Ghosh
//
//  A value kept in UserDefaults between launches.

import Foundation

struct SavedValue<Value: Codable> {
    let key: String
    var defaults = UserDefaults.standard

    func load() -> Value? {
        defaults.data(forKey: key).flatMap { try? JSONDecoder().decode(Value.self, from: $0) }
    }

    func save(_ value: Value) {
        defaults.set(try? JSONEncoder().encode(value), forKey: key)
    }
}
