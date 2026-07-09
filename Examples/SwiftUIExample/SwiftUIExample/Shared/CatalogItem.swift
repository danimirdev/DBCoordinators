//
//  CatalogItem.swift
//  SwiftUIExample
//
//  A tiny domain model shared by the SwiftUI and UIKit demos so both
//  flows navigate over the same data.
//

import Foundation

struct CatalogItem: Identifiable, Hashable {
    let id: String
    let name: String
    let subtitle: String
    let detail: String
}

enum CatalogData {
    static let items: [CatalogItem] = [
        CatalogItem(
            id: "coordinator",
            name: "Coordinator",
            subtitle: "The decision-making unit",
            detail: "A coordinator owns navigation logic. It subscribes to screen events and decides where to go next, keeping view code free of routing."
        ),
        CatalogItem(
            id: "navigation-context",
            name: "NavigationContext",
            subtitle: "The presentation façade",
            detail: "Coordinators delegate the actual push/present/dismiss to a NavigationContext. UIKit uses UIKitNavigationContext; SwiftUI uses the typed SwiftUINavigationContext."
        ),
        CatalogItem(
            id: "screen-module",
            name: "ScreenModule",
            subtitle: "Screen ↔ event stream",
            detail: "A ScreenModule pairs a screen with a typed Combine event stream. The screen emits events; it never knows which coordinator listens."
        ),
        CatalogItem(
            id: "tab-container",
            name: "TabContainerCoordinator",
            subtitle: "Parent of tab flows",
            detail: "A tab container owns one child coordinator per tab. findTop() follows the selected tab down to the deepest visible coordinator."
        )
    ]

    static func item(id: String) -> CatalogItem? {
        items.first { $0.id == id }
    }
}
