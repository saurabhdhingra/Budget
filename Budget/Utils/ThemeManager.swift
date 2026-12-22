//
//  ThemeManager.swift
//  Budget
//
//  Light / Dark / Follow System, driven by the Profile appearance toggles.
//

import Combine
import SwiftUI

final class ThemeManager: ObservableObject {
    static let shared = ThemeManager()

    @AppStorage("appearance.followSystem") var followSystemTheme: Bool = true {
        didSet { objectWillChange.send() }
    }
    @AppStorage("appearance.darkMode") var darkMode: Bool = false {
        didSet { objectWillChange.send() }
    }

    /// nil = follow system.
    var resolvedColorScheme: ColorScheme? {
        followSystemTheme ? nil : (darkMode ? .dark : .light)
    }
}
