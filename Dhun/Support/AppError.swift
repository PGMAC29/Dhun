//  AppError.swift
//  Author: Prakritish Ghosh
//
//  An error whose text is written for the person using the app.

import Foundation

struct AppError: LocalizedError {
    let message: String
    init(_ message: String) { self.message = message }
    var errorDescription: String? { message }
}

extension Error {
    /// True when work was stopped on purpose, which isn't worth reporting.
    var isCancellation: Bool {
        self is CancellationError || (self as? URLError)?.code == .cancelled
    }
}
