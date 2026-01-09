//
//  CurrentUserKey.swift
//  MyCloset
//
//  Created on 2026-01-09.
//

import SwiftUI

private struct CurrentUserKey: EnvironmentKey {
    static let defaultValue: UserProfile? = nil
}

extension EnvironmentValues {
    var currentUser: UserProfile? {
        get { self[CurrentUserKey.self] }
        set { self[CurrentUserKey.self] = newValue }
    }
}
