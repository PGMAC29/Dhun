//  Theme.swift
//  Author: Prakritish Ghosh
//
//  Colours for light and dark mode, and the title font.

import SwiftUI
import UIKit

enum Theme {
    static let background = pair(light: (0.98, 0.965, 0.945), dark: (0.035, 0.031, 0.035))
    static let card = pair(light: (1, 1, 1), dark: (0.11, 0.098, 0.094))
    static let filler = pair(light: (0.90, 0.875, 0.845), dark: (0.17, 0.155, 0.15))
    static let gold = pair(light: (0.56, 0.38, 0.12), dark: (0.93, 0.77, 0.56))
    /// Text and icons placed on gold.
    static let onGold = pair(light: (1, 1, 1), dark: (0.08, 0.06, 0.04))

    static func title(_ size: Font.TextStyle) -> Font { .system(size, design: .serif).weight(.semibold) }

    private static func pair(light: (Double, Double, Double), dark: (Double, Double, Double)) -> Color {
        Color(uiColor: UIColor { traits in
            let (red, green, blue) = traits.userInterfaceStyle == .dark ? dark : light
            return UIColor(red: red, green: green, blue: blue, alpha: 1)
        })
    }
}
