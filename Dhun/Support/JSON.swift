//  JSON.swift
//  Author: Prakritish Ghosh
//
//  Reads deeply nested JSON without a chain of casts. A missing step gives an
//  empty value instead of a crash: json["contents"]["title"].string

import Foundation

/// Unchecked because `Any` can't be proven safe, but the value never changes after it's read.
struct JSON: @unchecked Sendable {
    private let value: Any?

    init(_ value: Any?) { self.value = value }

    init(data: Data) throws { value = try JSONSerialization.jsonObject(with: data) }

    subscript(key: String) -> JSON { JSON((value as? [String: Any])?[key]) }

    var string: String? { value as? String }
    var int: Int? { value as? Int }
    var exists: Bool { value != nil }
    var array: [JSON] { (value as? [Any] ?? []).map { JSON($0) } }

    /// Every value stored under `key`, at any depth.
    func all(_ key: String) -> [JSON] {
        guard let object = value as? [String: Any] else { return array.flatMap { $0.all(key) } }
        let here = object[key].map { [JSON($0)] } ?? []
        let deeper = object.filter { $0.key != key }.values.flatMap { JSON($0).all(key) }
        return here + deeper
    }
}
