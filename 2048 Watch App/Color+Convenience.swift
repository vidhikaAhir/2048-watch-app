// Color+Convenience.swift
// Helpers for concise color creation

import SwiftUI

extension Color {
    init(white: Double, opacity: Double) {
        self.init(.sRGB, red: white, green: white, blue: white, opacity: opacity)
    }
}
