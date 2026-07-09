//
//  CatalogDestination.swift
//  SwiftUIExample
//
//  Typed destinations for the SwiftUI catalog flow. Conforming to
//  `NavigationDestination` (Hashable & Sendable) is all the registry needs.
//

import CoordinatorsSwiftUI

enum CatalogDestination: NavigationDestination {
    case list
    case detail(id: String)
}

enum SettingsDestination: NavigationDestination {
    case root
    case info
}
